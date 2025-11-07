#!/bin/bash
# ===================================================================
# Docker Installation and Setup Script for Trantech API
# Purpose: ติดตั้งและจัดการ Docker containers
# ===================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Docker Setup for Trantech API        ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# Configuration
PROJECT_NAME="trantech-api"
COMPOSE_FILE="docker-compose.yml"
DEV_COMPOSE_FILE="docker-compose.dev.yml"
ENV_FILE=".env"

# ===================================================================
# UTILITY FUNCTIONS
# ===================================================================

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

# ===================================================================
# DOCKER INSTALLATION FUNCTIONS
# ===================================================================

install_docker() {
    log_info "Installing Docker..."
    
    # Detect OS
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        install_docker_linux
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        install_docker_macos
    elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
        install_docker_windows
    else
        log_error "Unsupported operating system: $OSTYPE"
        exit 1
    fi
}

install_docker_linux() {
    log_info "Installing Docker on Linux..."
    
    # Update package index
    sudo apt-get update
    
    # Install required packages
    sudo apt-get install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release
    
    # Add Docker's official GPG key
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    
    # Add Docker repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Install Docker Engine
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    
    # Add current user to docker group
    sudo usermod -aG docker $USER
    
    log_success "Docker installed successfully on Linux"
    log_warning "Please logout and login again to use Docker without sudo"
}

install_docker_macos() {
    log_info "Installing Docker on macOS..."
    
    if check_command brew; then
        # Install using Homebrew
        brew install --cask docker
        log_success "Docker installed via Homebrew"
        log_info "Please start Docker Desktop from Applications"
    else
        log_warning "Homebrew not found. Please install Docker Desktop manually:"
        log_info "1. Go to https://docs.docker.com/desktop/mac/install/"
        log_info "2. Download Docker Desktop for Mac"
        log_info "3. Install and start Docker Desktop"
    fi
}

install_docker_windows() {
    log_warning "Please install Docker Desktop for Windows manually:"
    log_info "1. Go to https://docs.docker.com/desktop/windows/install/"
    log_info "2. Download Docker Desktop for Windows"
    log_info "3. Install and start Docker Desktop"
    log_info "4. Enable WSL 2 if prompted"
}

install_docker_compose() {
    log_info "Installing Docker Compose..."
    
    if check_command docker && docker compose version >/dev/null 2>&1; then
        log_success "Docker Compose already installed"
        return 0
    fi
    
    # Install Docker Compose v2 (standalone)
    COMPOSE_VERSION="v2.21.0"
    DOCKER_CONFIG=${DOCKER_CONFIG:-$HOME/.docker}
    mkdir -p $DOCKER_CONFIG/cli-plugins
    
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        curl -SL https://github.com/docker/compose/releases/download/$COMPOSE_VERSION/docker-compose-linux-x86_64 -o $DOCKER_CONFIG/cli-plugins/docker-compose
        chmod +x $DOCKER_CONFIG/cli-plugins/docker-compose
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        curl -SL https://github.com/docker/compose/releases/download/$COMPOSE_VERSION/docker-compose-darwin-x86_64 -o $DOCKER_CONFIG/cli-plugins/docker-compose
        chmod +x $DOCKER_CONFIG/cli-plugins/docker-compose
    fi
    
    log_success "Docker Compose installed successfully"
}

# ===================================================================
# SETUP FUNCTIONS
# ===================================================================

check_requirements() {
    log_info "Checking requirements..."
    
    # Check if Docker is installed
    if ! check_command docker; then
        log_warning "Docker not found. Installing..."
        install_docker
    else
        log_success "Docker is installed"
    fi
    
    # Check if Docker is running
    if ! docker info >/dev/null 2>&1; then
        log_error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    
    # Check Docker Compose
    if ! docker compose version >/dev/null 2>&1; then
        log_warning "Docker Compose not found. Installing..."
        install_docker_compose
    else
        log_success "Docker Compose is available"
    fi
    
    # Check required files
    if [ ! -f "$COMPOSE_FILE" ]; then
        log_error "docker-compose.yml not found in current directory"
        exit 1
    fi
    
    if [ ! -f "$ENV_FILE" ]; then
        log_warning ".env file not found. Creating from example..."
        if [ -f ".env.example" ]; then
            cp .env.example .env
            log_success ".env file created from example"
        else
            create_env_file
        fi
    fi
}

create_env_file() {
    log_info "Creating .env file..."
    
    cat > .env << EOF
# Database Configuration
DB_HOST=mysql
DB_PORT=3306
DB_USER=admin
DB_PASSWORD=AdminPass2025!
DB_NAME=trantech_billadvsendsystem
DB_ROOT_PASSWORD=RootPass2025!

# JWT Configuration
JWT_SECRET=your-super-secret-jwt-key-2025
JWT_REFRESH_SECRET=your-super-secret-refresh-key-2025

# API Configuration
NODE_ENV=production
PORT=3000
API_VERSION=v1

# Kong Configuration
KONG_ADMIN_URL=http://kong:8001
KONG_PROXY_URL=http://kong:8000
KONG_DATABASE=postgres
KONG_PG_HOST=kong-db
KONG_PG_USER=kong
KONG_PG_PASSWORD=KongPass2025!
KONG_PG_DATABASE=kong

# Grafana Configuration
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=grafana_admin_2025

# Prometheus Configuration
PROMETHEUS_RETENTION_TIME=30d

# Domain Configuration (for production)
DOMAIN=localhost
ACME_EMAIL=admin@yourdomain.com
EOF

    log_success ".env file created with default values"
    log_warning "Please review and update .env file with your actual values"
}

# ===================================================================
# DOCKER MANAGEMENT FUNCTIONS
# ===================================================================

build_images() {
    log_info "Building Docker images..."
    
    docker compose build
    
    if [ $? -eq 0 ]; then
        log_success "Docker images built successfully"
    else
        log_error "Failed to build Docker images"
        exit 1
    fi
}

start_services() {
    local mode="${1:-production}"
    
    log_info "Starting services in $mode mode..."
    
    if [ "$mode" = "development" ]; then
        if [ -f "$DEV_COMPOSE_FILE" ]; then
            docker compose -f "$COMPOSE_FILE" -f "$DEV_COMPOSE_FILE" up -d
        else
            log_warning "Development compose file not found. Using production mode."
            docker compose up -d
        fi
    else
        docker compose up -d
    fi
    
    if [ $? -eq 0 ]; then
        log_success "Services started successfully"
        show_service_status
    else
        log_error "Failed to start services"
        exit 1
    fi
}

stop_services() {
    log_info "Stopping services..."
    
    docker compose down
    
    if [ $? -eq 0 ]; then
        log_success "Services stopped successfully"
    else
        log_error "Failed to stop services"
    fi
}

restart_services() {
    log_info "Restarting services..."
    stop_services
    sleep 2
    start_services
}

show_service_status() {
    log_info "Service Status:"
    echo
    docker compose ps
    echo
    
    log_info "Service URLs:"
    echo -e "  ${GREEN}API:${NC}        http://localhost:8000"
    echo -e "  ${GREEN}API Docs:${NC}   http://localhost:8000/api-docs"
    echo -e "  ${GREEN}Grafana:${NC}    http://localhost:3001"
    echo -e "  ${GREEN}Traefik:${NC}    http://localhost:8080"
    echo
}

show_logs() {
    local service="$1"
    
    if [ -z "$service" ]; then
        log_info "Showing logs for all services..."
        docker compose logs -f
    else
        log_info "Showing logs for service: $service"
        docker compose logs -f "$service"
    fi
}

clean_up() {
    log_info "Cleaning up Docker resources..."
    
    # Stop and remove containers
    docker compose down --volumes --remove-orphans
    
    # Remove unused images
    docker image prune -f
    
    # Remove unused volumes
    docker volume prune -f
    
    # Remove unused networks
    docker network prune -f
    
    log_success "Docker cleanup completed"
}

# ===================================================================
# BACKUP AND RESTORE FUNCTIONS
# ===================================================================

backup_data() {
    local backup_dir="./backups/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$backup_dir"
    
    log_info "Creating backup in $backup_dir..."
    
    # Backup database
    docker compose exec -T mysql mysqldump \
        -u root -p"${DB_ROOT_PASSWORD:-RootPass2025!}" \
        --all-databases > "$backup_dir/database.sql"
    
    # Backup volumes
    docker run --rm \
        -v "${PROJECT_NAME}_mysql_data":/volume \
        -v "$(pwd)/$backup_dir":/backup \
        alpine:latest \
        tar czf /backup/mysql_data.tar.gz -C /volume .
    
    log_success "Backup created in $backup_dir"
}

restore_data() {
    local backup_dir="$1"
    
    if [ -z "$backup_dir" ] || [ ! -d "$backup_dir" ]; then
        log_error "Backup directory not found: $backup_dir"
        exit 1
    fi
    
    log_info "Restoring from backup: $backup_dir"
    
    # Restore database
    if [ -f "$backup_dir/database.sql" ]; then
        docker compose exec -T mysql mysql \
            -u root -p"${DB_ROOT_PASSWORD:-RootPass2025!}" < "$backup_dir/database.sql"
        log_success "Database restored"
    fi
    
    # Restore volumes
    if [ -f "$backup_dir/mysql_data.tar.gz" ]; then
        docker run --rm \
            -v "${PROJECT_NAME}_mysql_data":/volume \
            -v "$(pwd)/$backup_dir":/backup \
            alpine:latest \
            tar xzf /backup/mysql_data.tar.gz -C /volume
        log_success "Volume data restored"
    fi
}

# ===================================================================
# HEALTH CHECK FUNCTIONS
# ===================================================================

health_check() {
    log_info "Performing health check..."
    
    # Check if containers are running
    if ! docker compose ps | grep -q "Up"; then
        log_error "No containers are running"
        return 1
    fi
    
    # Check API health
    if curl -s http://localhost:8000/health >/dev/null 2>&1; then
        log_success "API is healthy"
    else
        log_error "API health check failed"
        return 1
    fi
    
    # Check database connection
    if docker compose exec -T mysql mysql -u root -p"${DB_ROOT_PASSWORD:-RootPass2025!}" -e "SELECT 1" >/dev/null 2>&1; then
        log_success "Database is healthy"
    else
        log_error "Database health check failed"
        return 1
    fi
    
    log_success "All services are healthy"
    return 0
}

# ===================================================================
# MAIN FUNCTION
# ===================================================================

show_help() {
    echo -e "${BLUE}Docker Setup Script for Trantech API${NC}"
    echo
    echo "Usage: $0 [command] [options]"
    echo
    echo "Commands:"
    echo "  install       - Install Docker and Docker Compose"
    echo "  setup         - Setup and start all services"
    echo "  build         - Build Docker images"
    echo "  start         - Start services (production mode)"
    echo "  start-dev     - Start services (development mode)"
    echo "  stop          - Stop all services"
    echo "  restart       - Restart all services"
    echo "  status        - Show service status"
    echo "  logs [service] - Show logs (all services or specific service)"
    echo "  health        - Perform health check"
    echo "  backup        - Create backup"
    echo "  restore <dir> - Restore from backup"
    echo "  cleanup       - Clean up Docker resources"
    echo "  help          - Show this help message"
    echo
    echo "Examples:"
    echo "  $0 setup                    # Initial setup"
    echo "  $0 start                    # Start in production mode"
    echo "  $0 start-dev                # Start in development mode"
    echo "  $0 logs api                 # Show API logs"
    echo "  $0 restore ./backups/backup # Restore from backup"
    echo
}

main() {
    case "${1:-help}" in
        "install")
            install_docker
            install_docker_compose
            ;;
        "setup")
            check_requirements
            build_images
            start_services
            ;;
        "build")
            check_requirements
            build_images
            ;;
        "start")
            check_requirements
            start_services production
            ;;
        "start-dev")
            check_requirements
            start_services development
            ;;
        "stop")
            stop_services
            ;;
        "restart")
            restart_services
            ;;
        "status")
            show_service_status
            ;;
        "logs")
            show_logs "$2"
            ;;
        "health")
            health_check
            ;;
        "backup")
            backup_data
            ;;
        "restore")
            restore_data "$2"
            ;;
        "cleanup")
            clean_up
            ;;
        "help"|*)
            show_help
            ;;
    esac
}

# Run main function with all arguments
main "$@"