# Çok aşamalı: derleme SDK imajında, çalışma küçük ASP.NET imajında.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY src/RaporIstatistik/RaporIstatistik.csproj src/RaporIstatistik/
RUN dotnet restore src/RaporIstatistik/RaporIstatistik.csproj
COPY src/ src/
RUN dotnet publish src/RaporIstatistik/RaporIstatistik.csproj \
    -c Release -o /app --no-restore

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app .
# İmajın hazır, yetkisiz kullanıcısı; servis root olarak çalışmaz.
USER $APP_UID
EXPOSE 8080
# ADR-04: her servis health check ile gelir. İmajda curl yok; aynı ikili kendi
# /health ucunu sorar (Healthcheck.cs), sağlıklıysa 0 ile çıkar.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["dotnet", "RaporIstatistik.dll", "--healthcheck"]
ENTRYPOINT ["dotnet", "RaporIstatistik.dll"]
