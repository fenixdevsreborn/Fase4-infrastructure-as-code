Copilot said: # 🟧 Plano de Evolução Tech Challenge
🟧 Plano de Evolução Tech Challenge FIAP — AWS Only
Perfeito! Vou elaborar um plano detalhado 100% AWS para sua Fase 4. Tudo integrado na mesma região e com máxima simplicidade.

🏗️ Infraestrutura AWS — Arquitetura Completa
Code
┌────────────────────────────────────────────────────────────┐
│                     AWS Region (us-east-1)                 │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  EKS Cluster (Kubernetes Gerenciado)                │  │
│  │  ┌────────────┐ ┌────────────┐ ┌──────────────────┐ │  │
│  │  │ UsersAPI   │ │ GamesAPI   │ │ PaymentsAPI      │ │  │
│  │  │ (3 replicas)│ │(3 replicas) │ │NotificationAPI  │ │  │
│  │  └────────────┘ └────────────┘ └──────────────────┘ │  │
│  │                                                      │  │
│  │  ┌─────��──────────────────────────────────────────┐ │  │
│  │  │  AWS Load Balancer Controller (Ingress)       │ │  │
│  │  └────────────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────────────┘  │
│           │                    │                    │       │
│        ┌──▼──┐            ┌────▼──┐           ┌────▼────┐  │
│        │ ECR │            │ ECR   │           │  ECR    │  │
│        └─────┘            └───────┘           └─────────┘  │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Data Layer                                         │   │
│  │  ┌──────────────┐ ┌──────────────┐ ┌────────────┐  │   │
│  │  │  DynamoDB    │ │  ElastiCache │ │ OpenSearch │  │   │
│  │  │  (NoSQL)     │ │  (Redis)     │ │(Busca)     │  │   │
│  │  └──────────────┘ └──────────────┘ └────────────┘  │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Observabilidade & Segurança                       │   │
│  │  ┌──────────────┐ ┌─────────────────────────────┐  │   │
│  │  │ CloudWatch   │ │  Secrets Manager + IAM      │  │   │
│  │  │ Logs/Metrics │ │  (IRSA para Pods)           │  │   │
│  │  └──────────────┘ └─────────────────────────────┘  │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                             │
└────────────────────────────────────────────────────────────┘
📋 FASE 1: Provisionamento Infraestrutura AWS (Semana 1)
1.1 Criar EKS Cluster
bash
# Pré-requisitos: AWS CLI v2 + eksctl instalados
# https://docs.aws.amazon.com/eks/latest/userguide/getting-started-eksctl.html

# Criar cluster EKS com 3 nodes
eksctl create cluster \
  --name fcg-cluster \
  --region us-east-1 \
  --nodegroup-name ng-primary \
  --node-type t3.medium \
  --nodes 3 \
  --nodes-min 3 \
  --nodes-max 10 \
  --managed \
  --enable-ssm \
  --enable-logging='api,audit,authenticator,controllerManager,scheduler'

# Verificar cluster
kubectl cluster-info
kubectl get nodes
Resultado esperado: 3 nodes EKS rodando, kubeconfig atualizado localmente.

1.2 Criar Repositórios ECR
bash
# Para cada API
aws ecr create-repository \
  --repository-name fcg/users-api \
  --region us-east-1

aws ecr create-repository \
  --repository-name fcg/games-api \
  --region us-east-1

aws ecr create-repository \
  --repository-name fcg/payments-api \
  --region us-east-1

aws ecr create-repository \
  --repository-name fcg/notification-api \
  --region us-east-1

# Listar repos criados
aws ecr describe-repositories --region us-east-1
1.3 Provisionar DynamoDB
Para GamesAPI (Catálogo de Jogos):

bash
aws dynamodb create-table \
  --table-name Games \
  --attribute-definitions \
    AttributeName=GameId,AttributeType=S \
    AttributeName=CreatedAt,AttributeType=S \
  --key-schema \
    AttributeName=GameId,KeyType=HASH \
    AttributeName=CreatedAt,KeyType=RANGE \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1

# Verificar
aws dynamodb describe-table --table-name Games --region us-east-1
Opcional - Tabelas adicionais:

bash
# Para Avaliações/Reviews
aws dynamodb create-table \
  --table-name GameReviews \
  --attribute-definitions \
    AttributeName=ReviewId,AttributeType=S \
    AttributeName=GameId,AttributeType=S \
  --key-schema \
    AttributeName=ReviewId,KeyType=HASH \
  --global-secondary-indexes \
    IndexName=GameIdIndex,Keys='{AttributeName=GameId,KeyType=HASH}',Projection='{ProjectionType=ALL}',ProvisionedThroughput='{ReadCapacityUnits=5,WriteCapacityUnits=5}' \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
1.4 Provisionar ElastiCache Redis
bash
# Criar subnet group para ElastiCache (precisa estar no VPC do EKS)
aws elasticache create-cache-subnet-group \
  --cache-subnet-group-name fcg-subnet-group \
  --description "Subnet group for FCG Redis" \
  --subnet-ids subnet-xxxxx subnet-yyyyy subnet-zzzzz \
  --region us-east-1

# Criar cluster Redis (single-node para dev, multi-node para prod)
aws elasticache create-cache-cluster \
  --cache-cluster-id fcg-redis \
  --cache-node-type cache.t3.micro \
  --engine redis \
  --engine-version 7.0 \
  --num-cache-nodes 1 \
  --cache-subnet-group-name fcg-subnet-group \
  --security-group-ids sg-xxxxx \
  --region us-east-1

# Obter endpoint
aws elasticache describe-cache-clusters \
  --cache-cluster-id fcg-redis \
  --show-cache-node-info \
  --region us-east-1
Resultado: Algo como fcg-redis.xxxxx.ng.0001.use1.cache.amazonaws.com:6379

1.5 Provisionar Amazon OpenSearch
bash
# Criar domínio OpenSearch (equivalente Elasticsearch)
aws opensearch create-domain \
  --domain-name fcg-search \
  --engine-version "OpenSearch_2.7" \
  --domain-endpoint-options EnforceHTTPS=true,TlsSecurityPolicy=Policy-Min-TLS-1-2-2019-07 \
  --node-to-node-encryption-options Enabled=true \
  --encryption-at-rest-options Enabled=true \
  --elasticsearch-cluster-config InstanceType=t3.small.search,InstanceCount=2 \
  --ebs-options EBSEnabled=true,VolumeType=gp2,VolumeSize=20 \
  --access-policies file://opensearch-access-policy.json \
  --region us-east-1

# Criar arquivo: opensearch-access-policy.json
cat > opensearch-access-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "*"
      },
      "Action": "es:*",
      "Resource": "arn:aws:es:us-east-1:ACCOUNT_ID:domain/fcg-search/*"
    }
  ]
}
EOF
1.6 Criar AWS Secrets Manager
bash
# Armazenar credenciais DynamoDB, OpenSearch, Redis
aws secretsmanager create-secret \
  --name fcg/api-secrets \
  --description "Secrets for FCG APIs" \
  --secret-string '{
    "DynamoDB:TableName": "Games",
    "Redis:Connection": "fcg-redis.xxxxx.ng.0001.use1.cache.amazonaws.com:6379",
    "OpenSearch:Endpoint": "https://fcg-search.xxxxx.es.amazonaws.com",
    "CloudWatch:LogGroup": "/aws/eks/fcg-cluster"
  }' \
  --region us-east-1
1.7 CloudWatch Logs (já vem com EKS, mas validar)
bash
# Verificar log groups
aws logs describe-log-groups \
  --log-group-name-prefix "/aws/eks/fcg-cluster" \
  --region us-east-1
📝 FASE 2: Adaptar Código .NET para AWS (Semanas 2-3)
2.1 UsersAPI — Integração Redis (ElastiCache)
File: UsersAPI/src/Program.cs

C#
using StackExchange.Redis;
using Microsoft.Extensions.Caching.Distributed;

var builder = WebApplication.CreateBuilder(args);

// 1. CloudWatch Logs (AWS Logger for ASP.NET Core)
builder.Services.AddLogging(logging =>
{
    logging.ClearProviders();
    logging.AddAWSProvider(builder.Configuration.GetAWSLoggingConfigSection());
});

// 2. Redis Cache (ElastiCache)
var redisConnection = builder.Configuration["Redis:Connection"] 
    ?? throw new InvalidOperationException("Redis:Connection not configured");

builder.Services.AddStackExchangeRedisCache(options =>
{
    options.Configuration = redisConnection;
});

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var app = builder.Build();

app.UseSwagger();
app.UseSwaggerUI();

app.UseAuthorization();
app.MapControllers();

// Health Checks
app.MapGet("/health", () => Results.Ok(new { status = "healthy", timestamp = DateTime.UtcNow }));

app.MapGet("/ready", async (IDistributedCache cache) =>
{
    try
    {
        // Testar conexão com Redis
        await cache.GetAsync("health-check");
        return Results.Ok(new { ready = true });
    }
    catch (Exception ex)
    {
        app.Logger.LogError($"Ready check failed: {ex.Message}");
        return Results.StatusCode(StatusCodes.Status503ServiceUnavailable);
    }
});

app.Run();
File: UsersAPI/appsettings.json

JSON
{
  "Logging": {
    "LogLevel": {
      "Default": "Information"
    },
    "AWS": {
      "LogGroup": "/aws/eks/fcg-cluster/users-api",
      "Region": "us-east-1"
    }
  },
  "Redis": {
    "Connection": "localhost:6379"  // Dev local; em K8s será via ConfigMap
  }
}
NuGets necessários:

XML
<PackageReference Include="StackExchange.Redis" Version="2.7.0" />
<PackageReference Include="AWS.Logger.AspNetCore" Version="3.7.0" />
Exemplo de Controller com Cache:

C#
[ApiController]
[Route("api/[controller]")]
public class UsersController : ControllerBase
{
    private readonly IDistributedCache _cache;
    private readonly ILogger<UsersController> _logger;

    public UsersController(IDistributedCache cache, ILogger<UsersController> logger)
    {
        _cache = cache;
        _logger = logger;
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetUser(string id)
    {
        // Tentar buscar do cache
        var cachedUser = await _cache.GetStringAsync($"user_{id}");
        if (!string.IsNullOrEmpty(cachedUser))
        {
            _logger.LogInformation($"User {id} retrieved from cache");
            return Ok(JsonSerializer.Deserialize<User>(cachedUser));
        }

        // Se não está em cache, buscar do BD
        var user = await _userService.GetUserByIdAsync(id);
        if (user == null)
            return NotFound();

        // Armazenar em cache por 1 hora
        await _cache.SetStringAsync(
            $"user_{id}",
            JsonSerializer.Serialize(user),
            new DistributedCacheEntryOptions
            {
                AbsoluteExpirationRelativeToNow = TimeSpan.FromHours(1)
            }
        );

        return Ok(user);
    }
}
2.2 GamesAPI — DynamoDB + OpenSearch + Cache
File: GamesAPI/src/Services/DynamoDBService.cs

C#
using Amazon.DynamoDBv2;
using Amazon.DynamoDBv2.DocumentModel;
using AWS.Logger;

public interface IGameRepository
{
    Task<Game> GetGameByIdAsync(string gameId);
    Task<IEnumerable<Game>> GetAllGamesAsync();
    Task CreateGameAsync(Game game);
    Task UpdateGameAsync(Game game);
    Task DeleteGameAsync(string gameId);
}

public class DynamoDBGameRepository : IGameRepository
{
    private readonly Table _table;
    private readonly ILogger<DynamoDBGameRepository> _logger;

    public DynamoDBGameRepository(AmazonDynamoDBClient dynamoDbClient, ILogger<DynamoDBGameRepository> logger)
    {
        _table = Table.LoadTable(dynamoDbClient, "Games");
        _logger = logger;
    }

    public async Task<Game> GetGameByIdAsync(string gameId)
    {
        try
        {
            var doc = await _table.GetItemAsync(gameId, DateTime.UtcNow.ToString("O"));
            if (doc == null)
                return null;

            _logger.LogInformation($"Game {gameId} retrieved from DynamoDB");
            return MapDocumentToGame(doc);
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error retrieving game {gameId}: {ex.Message}");
            throw;
        }
    }

    public async Task CreateGameAsync(Game game)
    {
        try
        {
            game.GameId = Guid.NewGuid().ToString();
            game.CreatedAt = DateTime.UtcNow;

            var doc = new Document
            {
                ["GameId"] = game.GameId,
                ["CreatedAt"] = game.CreatedAt.ToString("O"),
                ["Title"] = game.Title,
                ["Description"] = game.Description,
                ["Price"] = game.Price,
                ["Genre"] = game.Genre,
                ["ReleaseDate"] = game.ReleaseDate.ToString("O")
            };

            await _table.PutItemAsync(doc);
            _logger.LogInformation($"Game {game.GameId} created in DynamoDB");
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error creating game: {ex.Message}");
            throw;
        }
    }

    // Outros métodos...
    public async Task<IEnumerable<Game>> GetAllGamesAsync()
    {
        var scanConfig = new ScanOperationConfig { };
        var search = _table.Scan(scanConfig);
        var result = new List<Game>();

        do
        {
            var items = await search.GetNextSetAsync();
            result.AddRange(items.Select(MapDocumentToGame));
        } while (!search.IsDone);

        return result;
    }

    public async Task UpdateGameAsync(Game game)
    {
        var doc = new Document
        {
            ["GameId"] = game.GameId,
            ["CreatedAt"] = game.CreatedAt.ToString("O"),
            ["Title"] = game.Title,
            ["Description"] = game.Description,
            ["Price"] = game.Price,
            ["Genre"] = game.Genre,
            ["ReleaseDate"] = game.ReleaseDate.ToString("O")
        };

        await _table.UpdateItemAsync(doc);
        _logger.LogInformation($"Game {game.GameId} updated in DynamoDB");
    }

    public async Task DeleteGameAsync(string gameId)
    {
        await _table.DeleteItemAsync(gameId);
        _logger.LogInformation($"Game {gameId} deleted from DynamoDB");
    }

    private Game MapDocumentToGame(Document doc)
    {
        return new Game
        {
            GameId = doc["GameId"].AsString(),
            Title = doc["Title"].AsString(),
            Description = doc["Description"].AsString(),
            Price = doc["Price"].AsDecimal(),
            Genre = doc["Genre"].AsString(),
            CreatedAt = DateTime.Parse(doc["CreatedAt"].AsString()),
            ReleaseDate = DateTime.Parse(doc["ReleaseDate"].AsString())
        };
    }
}
File: GamesAPI/src/Services/OpenSearchService.cs

C#
using Elastic.Clients.Elasticsearch;
using Elastic.Clients.Elasticsearch.QueryDsl;

public interface ISearchService
{
    Task IndexGameAsync(Game game);
    Task<IEnumerable<Game>> SearchGamesAsync(string query, int limit = 10);
    Task DeleteIndexAsync(string gameId);
}

public class OpenSearchService : ISearchService
{
    private readonly ElasticsearchClient _client;
    private readonly ILogger<OpenSearchService> _logger;
    private const string IndexName = "games";

    public OpenSearchService(ElasticsearchClient client, ILogger<OpenSearchService> logger)
    {
        _client = client;
        _logger = logger;
    }

    // Indexar game ao criar/atualizar
    public async Task IndexGameAsync(Game game)
    {
        try
        {
            var response = await _client.IndexAsync(
                new Game
                {
                    GameId = game.GameId,
                    Title = game.Title,
                    Description = game.Description,
                    Genre = game.Genre,
                    Price = game.Price
                },
                idx => idx.Index(IndexName).Id(game.GameId)
            );

            if (!response.IsValidResponse)
            {
                _logger.LogError($"Failed to index game {game.GameId}: {response.DebugInformation}");
                return;
            }

            _logger.LogInformation($"Game {game.GameId} indexed in OpenSearch");
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error indexing game: {ex.Message}");
        }
    }

    // Busca com fuzzy search
    public async Task<IEnumerable<Game>> SearchGamesAsync(string query, int limit = 10)
    {
        try
        {
            var searchResponse = await _client.SearchAsync<Game>(s => s
                .Index(IndexName)
                .Query(q => q
                    .MultiMatch(mm => mm
                        .Query(query)
                        .Fields(f => f
                            .Field(g => g.Title, 2.0)  // Boost título
                            .Field(g => g.Description)
                            .Field(g => g.Genre)
                        )
                        .Fuzziness(Fuzziness.Auto)  // Fuzzy Search
                    )
                )
                .Sort(so => so.Score(SortOrder.Desc))  // Ordenação por relevância
                .Size(limit)
            );

            if (!searchResponse.IsValidResponse)
            {
                _logger.LogError($"Search failed: {searchResponse.DebugInformation}");
                return Enumerable.Empty<Game>();
            }

            _logger.LogInformation($"Search for '{query}' returned {searchResponse.Documents.Count} results");
            return searchResponse.Documents;
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error searching games: {ex.Message}");
            return Enumerable.Empty<Game>();
        }
    }

    public async Task DeleteIndexAsync(string gameId)
    {
        try
        {
            var response = await _client.DeleteAsync(IndexName, gameId);
            if (response.IsValidResponse)
                _logger.LogInformation($"Game {gameId} removed from OpenSearch index");
        }
        catch (Exception ex)
        {
            _logger.LogError($"Error deleting game from index: {ex.Message}");
        }
    }
}
File: GamesAPI/src/Program.cs

C#
var builder = WebApplication.CreateBuilder(args);

// AWS Logger
builder.Services.AddLogging(logging =>
{
    logging.ClearProviders();
    logging.AddAWSProvider(builder.Configuration.GetAWSLoggingConfigSection());
});

// DynamoDB
var dynamoDbClient = new AmazonDynamoDBClient(RegionEndpoint.USEast1);
builder.Services.AddSingleton(dynamoDbClient);
builder.Services.AddScoped<IGameRepository, DynamoDBGameRepository>();

// OpenSearch (Elasticsearch)
var opensearchUri = new Uri(builder.Configuration["OpenSearch:Endpoint"] 
    ?? throw new InvalidOperationException("OpenSearch:Endpoint not configured"));
var settings = new ElasticsearchClientSettings(opensearchUri)
    .Authentication(new BasicAuthentication(
        builder.Configuration["OpenSearch:Username"],
        builder.Configuration["OpenSearch:Password"]
    ));
var elasticsearchClient = new ElasticsearchClient(settings);
builder.Services.AddSingleton(elasticsearchClient);
builder.Services.AddScoped<ISearchService, OpenSearchService>();

// Redis para cache adicional se necessário
builder.Services.AddStackExchangeRedisCache(options =>
{
    options.Configuration = builder.Configuration["Redis:Connection"];
});

builder.Services.AddControllers();
app.MapControllers();

app.MapGet("/health", () => Results.Ok(new { status = "healthy" }));
app.MapGet("/ready", async (IDistributedCache cache) =>
{
    try
    {
        await cache.GetAsync("health-check");
        return Results.Ok(new { ready = true });
    }
    catch
    {
        return Results.StatusCode(503);
    }
});

app.Run();
File: GamesAPI/src/Controllers/GamesController.cs

C#
[ApiController]
[Route("api/[controller]")]
public class GamesController : ControllerBase
{
    private readonly IGameRepository _repository;
    private readonly ISearchService _searchService;
    private readonly ILogger<GamesController> _logger;

    public GamesController(IGameRepository repository, ISearchService searchService, ILogger<GamesController> logger)
    {
        _repository = repository;
        _searchService = searchService;
        _logger = logger;
    }

    [HttpPost]
    public async Task<IActionResult> CreateGame([FromBody] Game game)
    {
        await _repository.CreateGameAsync(game);
        await _searchService.IndexGameAsync(game);  // Indexar no OpenSearch
        
        _logger.LogInformation($"Game {game.GameId} created successfully");
        return CreatedAtAction(nameof(GetGame), new { id = game.GameId }, game);
    }

    [HttpPut("{id}")]
    public async Task<IActionResult> UpdateGame(string id, [FromBody] Game game)
    {
        game.GameId = id;
        await _repository.UpdateGameAsync(game);
        await _searchService.IndexGameAsync(game);  // Atualizar índice
        
        return Ok(game);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> DeleteGame(string id)
    {
        await _repository.DeleteGameAsync(id);
        await _searchService.DeleteIndexAsync(id);  // Remover do índice
        
        return NoContent();
    }

    [HttpGet("{id}")]
    public async Task<IActionResult> GetGame(string id)
    {
        var game = await _repository.GetGameByIdAsync(id);
        if (game == null)
            return NotFound();
        return Ok(game);
    }

    // **BUSCA AVANÇADA COM FUZZY SEARCH**
    [HttpGet("search")]
    public async Task<IActionResult> SearchGames([FromQuery] string q, [FromQuery] int limit = 10)
    {
        if (string.IsNullOrWhiteSpace(q))
            return BadRequest("Query parameter 'q' is required");

        var results = await _searchService.SearchGamesAsync(q, limit);
        
        _logger.LogInformation($"Search results: {results.Count()} games found for query '{q}'");
        return Ok(results);
    }
}
NuGets necessários:

XML
<PackageReference Include="AWSSDK.DynamoDBv2" Version="3.7.0" />
<PackageReference Include="Elastic.Clients.Elasticsearch" Version="8.10.0" />
<PackageReference Include="StackExchange.Redis" Version="2.7.0" />
<PackageReference Include="AWS.Logger.AspNetCore" Version="3.7.0" />
2.3 PaymentsAPI — CloudWatch Logs
File: PaymentsAPI/src/Program.cs

C#
var builder = WebApplication.CreateBuilder(args);

// CloudWatch Logs
builder.Services.AddLogging(logging =>
{
    logging.ClearProviders();
    logging.AddAWSProvider(builder.Configuration.GetAWSLoggingConfigSection());
});

builder.Services.AddControllers();

var app = builder.Build();

app.UseAuthorization();
app.MapControllers();

app.MapGet("/health", () => Results.Ok(new { status = "healthy" }));
app.MapGet("/ready", () => Results.Ok(new { ready = true }));

app.Run();
2.4 NotificationAPI — CloudWatch Logs
Similar ao PaymentsAPI.

🐳 FASE 3: Dockerização & CI/CD (Semanas 3-4)
3.1 Dockerfile para APIs .NET
File: Dockerfile (mesmo para todas as APIs)

Dockerfile
# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS builder
WORKDIR /src

COPY ["src/", "."]
RUN dotnet restore
RUN dotnet build -c Release -o /app/build

# Publish stage
FROM builder AS publish
RUN dotnet publish -c Release -o /app/publish

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app

COPY --from=publish /app/publish .

EXPOSE 8080

ENV ASPNETCORE_URLS=http://+:8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

ENTRYPOINT ["dotnet", "UsersAPI.dll"]  # Mude para o respectivo .dll
3.2 GitHub Actions Workflow
Crie em cada repositório: .github/workflows/deploy.yml

File: .github/workflows/deploy.yml (UsersAPI)

YAML
name: Build & Deploy UsersAPI

on:
  push:
    branches: [main]
    paths:
      - 'src/**'
      - 'Dockerfile'
      - '.github/workflows/deploy.yml'

env:
  AWS_REGION: us-east-1
  ECR_REPOSITORY: fcg/users-api
  EKS_CLUSTER_NAME: fcg-cluster
  DEPLOYMENT_NAME: users-api
  NAMESPACE: production

jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      image-uri: ${{ steps.image.outputs.image }}

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Setup .NET
        uses: actions/setup-dotnet@v4
        with:
          dotnet-version: '8.0'

      - name: Build & Test
        run: |
          dotnet build --configuration Release
          dotnet test --configuration Release --no-build --verbosity normal

      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: ${{ env.AWS_REGION }}

      - name: Login to ECR
        id: login-ecr
        uses: aws-actions/amazon-ecr-login@v2

      - name: Build, Tag, and Push Image
        id: image
        env:
          REGISTRY: ${{ steps.login-ecr.outputs.registry }}
          IMAGE_TAG: ${{ github.sha }}
        run: |
          docker build -t $REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG .
          docker push $REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG
          echo "image=$REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG" >> $GITHUB_OUTPUT

  deploy:
    needs: build
    runs-on: ubuntu-latest

    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: ${{ env.AWS_REGION }}

      - name: Update kubeconfig
        run: |
          aws eks update-kubeconfig \
            --region $AWS_REGION \
            --name $EKS_CLUSTER_NAME

      - name: Deploy to EKS
        run: |
          kubectl set image deployment/$DEPLOYMENT_NAME \
            $DEPLOYMENT_NAME=${{ needs.build.outputs.image-uri }} \
            -n $NAMESPACE \
            --record

          kubectl rollout status deployment/$DEPLOYMENT_NAME \
            -n $NAMESPACE \
            --timeout=5m

          echo "Deployment successful!"
⚙️ FASE 4: Manifestos Kubernetes (AWS)
4.1 Namespace & Secrets
File: infrastructure-as-code/k8s/01-namespace.yaml

YAML
apiVersion: v1
kind: Namespace
metadata:
  name: production
  labels:
    app: fcg
File: infrastructure-as-code/k8s/02-secrets.yaml

YAML
apiVersion: v1
kind: Secret
metadata:
  name: api-secrets
  namespace: production
type: Opaque
stringData:
  redis-connection: "fcg-redis.xxxxx.ng.0001.use1.cache.amazonaws.com:6379"
  opensearch-endpoint: "https://fcg-search.xxxxx.es.amazonaws.com"
  opensearch-username: "admin"
  opensearch-password: "YourSecurePassword123!"
  dynamodb-table-name: "Games"
4.2 Deployment UsersAPI com Redis
File: infrastructure-as-code/k8s/03-users-api-deployment.yaml

YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: users-api-config
  namespace: production
data:
  appsettings.json: |
    {
      "Logging": {
        "LogLevel": {
          "Default": "Information"
        },
        "AWS": {
          "LogGroup": "/aws/eks/fcg-cluster/users-api",
          "Region": "us-east-1"
        }
      },
      "Redis": {
        "Connection": "fcg-redis-service.production.svc.cluster.local:6379"
      }
    }

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: users-api
  namespace: production
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: users-api
  template:
    metadata:
      labels:
        app: users-api
    spec:
      serviceAccountName: users-api-sa
      containers:
      - name: users-api
        image: <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/fcg/users-api:latest
        imagePullPolicy: Always
        ports:
        - name: http
          containerPort: 8080
          protocol: TCP
        env:
        - name: ASPNETCORE_ENVIRONMENT
          value: Production
        - name: Redis__Connection
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: redis-connection
        - name: AWS_REGION
          value: us-east-1
        volumeMounts:
        - name: config
          mountPath: /etc/config
          readOnly: true
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 30
          periodSeconds: 10
          timeoutSeconds: 5
          failureThreshold: 3
        readinessProbe:
          httpGet:
            path: /ready
            port: http
          initialDelaySeconds: 10
          periodSeconds: 5
          timeoutSeconds: 3
          failureThreshold: 3
      volumes:
      - name: config
        configMap:
          name: users-api-config

---
apiVersion: v1
kind: Service
metadata:
  name: users-api-service
  namespace: production
  labels:
    app: users-api
spec:
  type: ClusterIP
  ports:
  - port: 80
    targetPort: http
    protocol: TCP
    name: http
  selector:
    app: users-api

---
apiVersion: autoscaling.k8s.io/v2
kind: HorizontalPodAutoscaler
metadata:
  name: users-api-hpa
  namespace: production
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: users-api
  minReplicas: 3
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
  - type: Resource
    resource:
      name: memory
      target:
        type: Utilization
        averageUtilization: 80
4.3 Deployment GamesAPI com DynamoDB + OpenSearch
File: infrastructure-as-code/k8s/04-games-api-deployment.yaml

YAML
apiVersion: v1
kind: ServiceAccount
metadata:
  name: games-api-sa
  namespace: production

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: games-api
  namespace: production
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: games-api
  template:
    metadata:
      labels:
        app: games-api
    spec:
      serviceAccountName: games-api-sa
      containers:
      - name: games-api
        image: <ACCOUNT_ID>.dkr.ecr.us-east-1.amazonaws.com/fcg/games-api:latest
        imagePullPolicy: Always
        ports:
        - name: http
          containerPort: 8080
        env:
        - name: ASPNETCORE_ENVIRONMENT
          value: Production
        - name: DynamoDB__TableName
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: dynamodb-table-name
        - name: OpenSearch__Endpoint
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: opensearch-endpoint
        - name: OpenSearch__Username
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: opensearch-username
        - name: OpenSearch__Password
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: opensearch-password
        - name: AWS_REGION
          value: us-east-1
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "1Gi"
            cpu: "1000m"
        livenessProbe:
          httpGet:
            path: /health
            port: http
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /ready
            port: http
          initialDelaySeconds: 10
          periodSeconds: 5

---
apiVersion: v1
kind: Service
metadata:
  name: games-api-service
  namespace: production
spec:
  type: ClusterIP
  ports:
  - port: 80
    targetPort: http
    protocol: TCP
  selector:
    app: games-api
4.4 Ingress com AWS Load Balancer Controller
File: infrastructure-as-code/k8s/05-ingress.yaml

YAML
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: fcg-ingress
  namespace: production
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
    alb.ingress.kubernetes.io/listen-ports: '[{"HTTP": 80}, {"HTTPS": 443}]'
    alb.ingress.kubernetes.io/ssl-redirect: '443'
spec:
  ingressClassName: alb
  rules:
  - host: api.fcgames.com
    http:
      paths:
      - path: /users
        pathType: Prefix
        backend:
          service:
            name: users-api-service
            port:
              number: 80
      - path: /games
        pathType: Prefix
        backend:
          service:
            name: games-api-service
            port:
              number: 80
      - path: /payments
        pathType: Prefix
        backend:
          service:
            name: payments-api-service
            port:
              number: 80
4.5 Instalar AWS Load Balancer Controller
bash
# Add Helm repo
helm repo add eks https://aws.github.io/eks-charts
helm repo update

# Install controller
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=fcg-cluster \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller

# Verificar
kubectl get deployment -n kube-system aws-load-balancer-controller
🔒 FASE 5: IRSA (IAM Roles for Service Accounts)
Permite que pods acessem AWS services sem hardcode de credenciais.

bash
# 1. Associar OIDC ao cluster
oidc_id=$(aws eks describe-cluster --name fcg-cluster --query "cluster.identity.oidc.issuer" --output text | cut -d '/' -f 5)

aws iam create-open-id-connect-provider \
  --url https://oidc.eks.us-east-1.amazonaws.com/id/$oidc_id \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 1b511abead59c6ce207077c0ef0285435f7d3e60

# 2. Criar Policy JSON para DynamoDB e OpenSearch
cat > policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:UpdateItem",
        "dynamodb:DeleteItem",
        "dynamodb:Query",
        "dynamodb:Scan"
      ],
      "Resource": "arn:aws:dynamodb:us-east-1:ACCOUNT_ID:table/Games"
    },
    {
      "Effect": "Allow",
      "Action": [
        "es:*"
      ],
      "Resource": "arn:aws:es:us-east-1:ACCOUNT_ID:domain/fcg-search/*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "arn:aws:logs:us-east-1:ACCOUNT_ID:log-group:/aws/eks/fcg-cluster*"
    }
  ]
}
EOF

# 3. Criar IAM Role
aws iam create-role \
  --role-name EKSFCGGamesAPIRole \
  --assume-role-policy-document '{
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Principal": {
          "Federated": "arn:aws:iam::ACCOUNT_ID:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/'$oidc_id'"
        },
        "Action": "sts:AssumeRoleWithWebIdentity",
        "Condition": {
          "StringEquals": {
            "oidc.eks.us-east-1.amazonaws.com/id/'$oidc_id':sub": "system:serviceaccount:production:games-api-sa"
          }
        }
      }
    ]
  }'

# 4. Attach policy
aws iam put-role-policy \
  --role-name EKSFCGGamesAPIRole \
  --policy-name EKSFCGGamesAPIPolicy \
  --policy-document file://policy.json

# 5. Anotar ServiceAccount com IAM Role ARN
kubectl annotate serviceaccount games-api-sa \
  -n production \
  eks.amazonaws.com/role-arn=arn:aws:iam::ACCOUNT_ID:role/EKSFCGGamesAPIRole \
  --overwrite
📊 Verificação e Deploy
bash
# 1. Aplicar todos os manifestos K8s
kubectl apply -f infrastructure-as-code/k8s/

# 2. Verificar deployments
kubectl get deployments -n production
kubectl get pods -n production
kubectl get svc -n production

# 3. Verificar logs de um pod
kubectl logs -f deployment/users-api -n production

# 4. Verificar Ingress (pode demorar alguns minutos)
kubectl get ingress -n production
📹 Vídeo Pitch — Checklist
✅ Mostrar cluster EKS no AWS Console
✅ kubectl get nodes e kubectl get pods -n production
✅ Live Deploy: Push code → Pipeline executa → Deploy automático (rolling update)
✅ Busca /games/search?q=zelda com Fuzzy Search
✅ Comparar resposta com/sem Redis (cache hit)
✅ CloudWatch Logs mostrando logs estruturados das APIs
✅ DynamoDB mostrando tabela "Games" populada
✅ OpenSearch mostrando índice "games" indexado
📁 Estrutura Final de Repositórios
Code
fenixdevsreborn/
├── Fase3-UsersAPI/
│   ├── .github/workflows/
│   │   └── deploy.yml
│   ├── src/
│   │   └── Program.cs (com Redis)
│   ├── Dockerfile
│   └── README.md
│
├── Fase3-GamesAPI/
│   ├── .github/workflows/
│   │   └── deploy.yml
│   ├── src/
│   │   ├── Controllers/
│   │   │   └── GamesController.cs (search endpoint)
│   │   ├── Services/
│   │   │   ├── DynamoDBGameRepository.cs
│   │   │   └── OpenSearchService.cs
│   │   └── Program.cs
│   ├── Dockerfile
│   └── README.md
│
├── Fase3-PaymentsAPI/
│   ├── .github/workflows/
│   │   └── deploy.yml
│   └── src/ (com CloudWatch logs)
│
├── Fase3-NotificationAPI/
│   ├── .github/workflows/
│   │   └── deploy.yml
│   └── src/ (com CloudWatch logs)
│
└── infrastructure-as-code/
    ├── k8s/
    │   ├── 01-namespace.yaml
    │   ├── 02-secrets.yaml
    │   ├── 03-users-api-deployment.yaml
    │   ├── 04-games-api-deployment.yaml
    │   ├── 05-ingress.yaml
    │   └── ...
    ├── terraform/ (opcional)
    ├── DEPLOYMENT_GUIDE.md
    └── README.md
🚀 Próximas Ações
Provisionar EKS, ECR, DynamoDB, Redis, OpenSearch na AWS
Clonar/adaptar código .NET com integrações AWS
Criar workflows GitHub Actions em cada repositório
Aplicar manifestos K8s no cluster
Testar pipeline end-to-end: Push → Build → Push ECR → Deploy EKS
Gravar vídeo pitch mostrando tudo funcionando
Documentar com README detalhado
Quer que eu elabore qualquer uma dessas seções com mais detalhes ou exemplos específicos?

Ask anything or type @ to add context

