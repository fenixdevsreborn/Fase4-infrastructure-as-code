# PowerShell Script: Create Terraform Infrastructure-as-Code Structure
# Projeto: FIAP Cloud Games - Fase 4

param(
    [string]$RootPath = "infrastructure-as-code",
    [switch]$Verbose = $false
)

# Funcao auxiliar para criar diretorios
function New-DirectoryStructure {
    param([string]$Path)
    
    if (-not (Test-Path -Path $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
        if ($Verbose) {
            Write-Host "[OK] Diretorio criado: $Path" -ForegroundColor Green
        }
    }
}

# Funcao auxiliar para criar arquivos vazios
function New-BlankFile {
    param([string]$Path)
    
    $parentPath = Split-Path -Parent $Path
    New-DirectoryStructure -Path $parentPath
    
    if (-not (Test-Path -Path $Path)) {
        New-Item -ItemType File -Path $Path -Force | Out-Null
        if ($Verbose) {
            Write-Host "[OK] Arquivo criado: $Path" -ForegroundColor Green
        }
    }
}

Write-Host "Creating Terraform directory structure..." -ForegroundColor Cyan

# TERRAFORM - BOOTSTRAP
$terraformBootstrapDir = "$RootPath/terraform/bootstrap"
New-DirectoryStructure -Path $terraformBootstrapDir
New-BlankFile -Path "$terraformBootstrapDir/main.tf"
New-BlankFile -Path "$terraformBootstrapDir/variables.tf"
New-BlankFile -Path "$terraformBootstrapDir/providers.tf"

# TERRAFORM - ENVIRONMENTS
$environments = @("dev", "staging", "prod")
foreach ($env in $environments) {
    $envPath = "$RootPath/terraform/environments/$env"
    New-DirectoryStructure -Path $envPath
    New-BlankFile -Path "$envPath/terraform.tfvars"
    New-BlankFile -Path "$envPath/backend.tf"
}

# TERRAFORM - MODULES - VPC
$vpcPath = "$RootPath/terraform/modules/vpc"
New-DirectoryStructure -Path $vpcPath
New-BlankFile -Path "$vpcPath/main.tf"
New-BlankFile -Path "$vpcPath/variables.tf"
New-BlankFile -Path "$vpcPath/outputs.tf"
New-BlankFile -Path "$vpcPath/security_groups.tf"

# TERRAFORM - MODULES - EKS
$eksPath = "$RootPath/terraform/modules/eks"
New-DirectoryStructure -Path $eksPath
New-BlankFile -Path "$eksPath/main.tf"
New-BlankFile -Path "$eksPath/variables.tf"
New-BlankFile -Path "$eksPath/outputs.tf"
New-BlankFile -Path "$eksPath/iam.tf"

# TERRAFORM - MODULES - ECR
$ecrPath = "$RootPath/terraform/modules/ecr"
New-DirectoryStructure -Path $ecrPath
New-BlankFile -Path "$ecrPath/main.tf"
New-BlankFile -Path "$ecrPath/variables.tf"
New-BlankFile -Path "$ecrPath/outputs.tf"

# TERRAFORM - MODULES - DYNAMODB
$dynamodbPath = "$RootPath/terraform/modules/dynamodb"
New-DirectoryStructure -Path $dynamodbPath
New-BlankFile -Path "$dynamodbPath/main.tf"
New-BlankFile -Path "$dynamodbPath/variables.tf"
New-BlankFile -Path "$dynamodbPath/outputs.tf"

# TERRAFORM - MODULES - ELASTICACHE
$elasticachePath = "$RootPath/terraform/modules/elasticache"
New-DirectoryStructure -Path $elasticachePath
New-BlankFile -Path "$elasticachePath/main.tf"
New-BlankFile -Path "$elasticachePath/variables.tf"
New-BlankFile -Path "$elasticachePath/outputs.tf"

# TERRAFORM - MODULES - OPENSEARCH
$opensearchPath = "$RootPath/terraform/modules/opensearch"
New-DirectoryStructure -Path $opensearchPath
New-BlankFile -Path "$opensearchPath/main.tf"
New-BlankFile -Path "$opensearchPath/variables.tf"
New-BlankFile -Path "$opensearchPath/outputs.tf"
New-BlankFile -Path "$opensearchPath/domain_policy.tf"

# TERRAFORM - MODULES - SECRETS MANAGER
$secretsPath = "$RootPath/terraform/modules/secrets_manager"
New-DirectoryStructure -Path $secretsPath
New-BlankFile -Path "$secretsPath/main.tf"
New-BlankFile -Path "$secretsPath/variables.tf"
New-BlankFile -Path "$secretsPath/outputs.tf"

# TERRAFORM - MODULES - IAM ROLES
$iamPath = "$RootPath/terraform/modules/iam_roles"
New-DirectoryStructure -Path $iamPath
New-BlankFile -Path "$iamPath/main.tf"
New-BlankFile -Path "$iamPath/variables.tf"
New-BlankFile -Path "$iamPath/outputs.tf"

# TERRAFORM - MODULES - CLOUDWATCH
$cloudwatchPath = "$RootPath/terraform/modules/cloudwatch"
New-DirectoryStructure -Path $cloudwatchPath
New-BlankFile -Path "$cloudwatchPath/main.tf"
New-BlankFile -Path "$cloudwatchPath/variables.tf"
New-BlankFile -Path "$cloudwatchPath/outputs.tf"

# TERRAFORM - MODULES - ALB CONTROLLER
$albPath = "$RootPath/terraform/modules/alb_controller"
New-DirectoryStructure -Path $albPath
New-BlankFile -Path "$albPath/main.tf"
New-BlankFile -Path "$albPath/variables.tf"
New-BlankFile -Path "$albPath/outputs.tf"
New-BlankFile -Path "$albPath/iam.tf"
New-BlankFile -Path "$albPath/alb-controller-policy.json"

# TERRAFORM - ROOT FILES
$terraformRootPath = "$RootPath/terraform"
New-BlankFile -Path "$terraformRootPath/main.tf"
New-BlankFile -Path "$terraformRootPath/variables.tf"
New-BlankFile -Path "$terraformRootPath/outputs.tf"
New-BlankFile -Path "$terraformRootPath/providers.tf"
New-BlankFile -Path "$terraformRootPath/locals.tf"
New-BlankFile -Path "$terraformRootPath/terraform.tfvars.example"
New-BlankFile -Path "$terraformRootPath/.terraform.lock.hcl"

Write-Host "Creating GitHub Actions workflows..." -ForegroundColor Cyan

# GITHUB ACTIONS
$githubWorkflowsPath = "$RootPath/.github/workflows"
New-DirectoryStructure -Path $githubWorkflowsPath
New-BlankFile -Path "$githubWorkflowsPath/terraform-validate.yml"
New-BlankFile -Path "$githubWorkflowsPath/terraform-plan.yml"
New-BlankFile -Path "$githubWorkflowsPath/terraform-apply.yml"
New-BlankFile -Path "$githubWorkflowsPath/terraform-destroy.yml"

Write-Host "Creating documentation files..." -ForegroundColor Cyan

# DOCUMENTATION
$docsPath = "$RootPath/docs"
New-DirectoryStructure -Path $docsPath
New-BlankFile -Path "$docsPath/BOOTSTRAP.md"
New-BlankFile -Path "$docsPath/TERRAFORM_GUIDE.md"
New-BlankFile -Path "$docsPath/STATE_MANAGEMENT.md"
New-BlankFile -Path "$docsPath/ADDING_RESOURCES.md"

# ROOT README
New-BlankFile -Path "$RootPath/README.md"

Write-Host "" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "SUCCESS: Estrutura criada com sucesso!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "" -ForegroundColor White

# Contar arquivos e diretorios criados
$allItems = Get-ChildItem -Path $RootPath -Recurse -Force
$directories = @($allItems | Where-Object { $_.PSIsContainer })
$files = @($allItems | Where-Object { -not $_.PSIsContainer })

Write-Host "Estrutura de diretorios:" -ForegroundColor Yellow
Write-Host ("  [DIR]  Diretorios: " + $directories.Count) -ForegroundColor Green
Write-Host ("  [FILE] Arquivos: " + $files.Count) -ForegroundColor Green

Write-Host "" -ForegroundColor White
Write-Host ("Caminho raiz: " + $RootPath) -ForegroundColor White
Write-Host "" -ForegroundColor White
Write-Host "Arvore de diretorios:" -ForegroundColor Yellow
Write-Host "" -ForegroundColor White

# Exibir arvore de diretorios
function Show-Tree {
    param(
        [string]$Path,
        [string]$Prefix = "",
        [int]$Depth = 0,
        [int]$MaxDepth = 10
    )
    
    if ($Depth -gt $MaxDepth) { return }
    
    $items = @(Get-ChildItem -Path $Path -Force -ErrorAction SilentlyContinue | Sort-Object { $_.PSIsContainer }, Name -Descending)
    
    for ($i = 0; $i -lt $items.Count; $i++) {
        $item = $items[$i]
        $isLast = $i -eq ($items.Count - 1)
        
        $current = if ($isLast) { "`-- " } else { "|-- " }
        $next = if ($isLast) { "    " } else { "|   " }
        
        if ($item.PSIsContainer) {
            Write-Host ($Prefix + $current + $item.Name + "/") -ForegroundColor Cyan
            Show-Tree -Path $item.FullName -Prefix ($Prefix + $next) -Depth ($Depth + 1) -MaxDepth $MaxDepth
        } else {
            Write-Host ($Prefix + $current + $item.Name) -ForegroundColor White
        }
    }
}

Show-Tree -Path $RootPath

Write-Host "" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Proximos passos:" -ForegroundColor Yellow
Write-Host "1. Navegar para: cd $RootPath" -ForegroundColor White
Write-Host "2. Preencher os arquivos .tf com o codigo" -ForegroundColor White
Write-Host "3. Fazer commit: git add ." -ForegroundColor White
Write-Host "4. git commit -m 'feat: add terraform iac'" -ForegroundColor White
Write-Host "5. Fazer push e criar PR para review" -ForegroundColor White
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "" -ForegroundColor White
Write-Host "Script finalizado com sucesso!" -ForegroundColor Green