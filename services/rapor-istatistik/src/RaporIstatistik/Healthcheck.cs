namespace RaporIstatistik;

/// <summary>
/// Konteyner sağlık denetimi (ADR-04: her servis health check ile gelir). ASP.NET
/// imajında curl yok; Dockerfile'daki HEALTHCHECK aynı ikiliyi <see cref="Argument"/>
/// ile çalıştırır, bu da kendi /health ucunu sorar.
/// </summary>
public static class Healthcheck
{
    public const string Argument = "--healthcheck";

    /// <summary>Konteynerin içinden servisin kendisi (port 8080, imajın varsayılanı).</summary>
    public static readonly Uri DefaultUri = new("http://127.0.0.1:8080/health");

    /// <summary>Docker'ın HEALTHCHECK zaman aşımından (5 sn) kısa.</summary>
    public static readonly TimeSpan Timeout = TimeSpan.FromSeconds(2);

    /// <summary>Sağlıklıysa 0, değilse 1 (Docker HEALTHCHECK çıkış kodu).</summary>
    public static async Task<int> RunAsync(HttpClient client, Uri uri)
    {
        try
        {
            using var response = await client.GetAsync(uri);
            return response.IsSuccessStatusCode ? 0 : 1;
        }
        catch (HttpRequestException)
        {
            return 1;
        }
        catch (TaskCanceledException)
        {
            return 1;
        }
    }
}
