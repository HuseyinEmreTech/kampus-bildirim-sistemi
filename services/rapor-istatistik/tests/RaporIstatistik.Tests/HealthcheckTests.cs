using System.Net;

namespace RaporIstatistik.Tests;

/// <summary>
/// Konteynerin HEALTHCHECK'i (ADR-04): imajda curl olmadığı için aynı ikili
/// <c>--healthcheck</c> ile kendi /health ucunu sorar; 0 sağlıklı, 1 sağlıksız.
/// </summary>
public sealed class HealthcheckTests
{
    [Fact]
    public async Task Healthy_ReturnsZeroAndAsksHealthEndpoint()
    {
        Uri? asked = null;
        var client = Client(request =>
        {
            asked = request.RequestUri;
            return new HttpResponseMessage(HttpStatusCode.OK);
        });

        var code = await Healthcheck.RunAsync(client, Healthcheck.DefaultUri);

        Assert.Equal(0, code);
        Assert.Equal("/health", asked?.AbsolutePath);
        Assert.Equal("127.0.0.1", asked?.Host);
    }

    [Fact]
    public async Task ServerError_ReturnsOne()
    {
        var client = Client(_ => new HttpResponseMessage(HttpStatusCode.ServiceUnavailable));

        Assert.Equal(1, await Healthcheck.RunAsync(client, Healthcheck.DefaultUri));
    }

    [Fact]
    public async Task Unreachable_ReturnsOne()
    {
        var client = Client(_ => throw new HttpRequestException("bağlantı reddedildi"));

        Assert.Equal(1, await Healthcheck.RunAsync(client, Healthcheck.DefaultUri));
    }

    [Fact]
    public async Task Timeout_ReturnsOne()
    {
        var client = Client(_ => throw new TaskCanceledException("zaman aşımı"));

        Assert.Equal(1, await Healthcheck.RunAsync(client, Healthcheck.DefaultUri));
    }

    private static HttpClient Client(Func<HttpRequestMessage, HttpResponseMessage> respond) =>
        new(new StubHandler(respond));

    private sealed class StubHandler(Func<HttpRequestMessage, HttpResponseMessage> respond)
        : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request, CancellationToken cancellationToken) =>
            Task.FromResult(respond(request));
    }
}
