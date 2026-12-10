# Compilar Angular 9
FROM node:12-alpine AS frontend-build
WORKDIR /src
COPY Angular-app/package.json Angular-app/package-lock.json ./
RUN npm ci
COPY Angular-app/ ./
RUN npm run build -- --configuration production

# Compilar el backend .NET Core 3.1
FROM mcr.microsoft.com/dotnet/sdk:3.1 AS api-build
WORKDIR /src
COPY AngularDotNetProject/ ./AngularDotNetProject/
WORKDIR /src/AngularDotNetProject/AngularDotNetProject
RUN dotnet publish AngularDotNetProject.API.csproj -c Release -o /app/publish

# Ejecutar el backend
FROM mcr.microsoft.com/dotnet/aspnet:3.1 AS api
WORKDIR /app
COPY --from=api-build /app/publish ./
EXPOSE 5000
ENV ASPNETCORE_URLS=http://+:5000
ENTRYPOINT ["dotnet", "AngularDotNetProject.API.dll"]

# Servir Angular con Nginx
FROM nginx:alpine AS web
COPY --from=frontend-build /src/dist/Angular-app/ /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80