# OmniFit

OmniFit is a full-stack workout tracker that allows a user to start a workout, log the reps and weight for each set, then complete it.

I built this to take an application all the way to production myself, from the React frontend and .NET API to provisioning the AWS infrastructure with Terraform.

**[Try it out here](https://omnifit.lukeatkinson.dev)**

## Tech Stack

| Layer           | Technology                                                |
| --------------- | --------------------------------------------------------- |
| Backend         | ASP.NET Core 10, Entity Framework Core, FluentValidation  |
| Frontend        | React 19, React Router, React Query, Tailwind CSS         |
| Database        | PostgreSQL 18                                             |
| Auth            | ASP.NET Identity + JWT Tokens                             |
| Infrastructure  | AWS, Cloudflare DNS, Terraform                            |
| Testing         | xUnit, TestContainers, Playwright                         |
| CI/CD           | GitHub Actions                                            |

## Architecture Diagram

```mermaid

graph LR
   User([Browser])

   subgraph AWS
      CF[CloudFront] --> S3[(React app)]
      GW[API Gateway] --> API[ECS Fargate: API]
      API --> DB[(Aurora PostgreSQL)]
      MIG[ECS Fargate: Migrations] --> DB
      ECR[ECR images]
   end

   User --> CF
   User --> GW
   GHA[GitHub Actions] --> ECR
   GHA --> MIG
   GHA --> API
```

## Run It Locally

You will need Docker Desktop.

1. Copy the example environment files:

```bash
cp .env.example .env
cp frontend/.env.example frontend/.env
```

2. Create `/backend/src/OmniFit.Api/appsettings.Development.json`:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Port=5432;Database=your_db_name;Username=your_username;Password=your_password"
  },

  "Jwt": {
    "Key": "your_jwt_key_at_least_32_characters_long",
    "Issuer": "omnifit_api",
    "Audience": "omnifit_web"
  }
}
```

3. Start everything:

```bash
docker-compose up --build
```

4. Open <http://localhost:5173> and register an account.

## Run the Tests

Backend tests require the .NET 10 SDK, as well as docker to be running:

```bash
cd backend
dotnet test
```

End-to-end tests require Node.js and the API & Postgres container to be running in Docker:

```bash
cd e2e
npm ci
npx playwright install
npm test
```
