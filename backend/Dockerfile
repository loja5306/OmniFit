FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /app
RUN dotnet tool install --global dotnet-ef
ENV PATH="$PATH:/root/.dotnet/tools"
COPY ["src/OmniFit.Api/OmniFit.Api.csproj", "src/OmniFit.Api/"]
COPY ["src/OmniFit.Application/OmniFit.Application.csproj", "src/OmniFit.Application/"]
COPY ["src/OmniFit.Infrastructure/OmniFit.Infrastructure.csproj", "src/OmniFit.Infrastructure/"]
COPY ["src/OmniFit.Domain/OmniFit.Domain.csproj", "src/OmniFit.Domain/"]
RUN dotnet restore "src/OmniFit.Api/OmniFit.Api.csproj"
COPY . .

FROM build AS publish
RUN dotnet publish src/OmniFit.Api/OmniFit.Api.csproj -c Release -o /app/publish

FROM build AS bundle
RUN dotnet ef migrations bundle \
    --project src/OmniFit.Infrastructure \
    --startup-project src/OmniFit.Api \
    --configuration Release \
    --output /app/efbundle

FROM mcr.microsoft.com/dotnet/aspnet:10.0
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=publish /app/publish .
COPY --from=bundle /app/efbundle .
ENTRYPOINT ["dotnet", "OmniFit.Api.dll"]