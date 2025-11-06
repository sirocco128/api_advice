#!/bin/bash
# ===================================================================
# Production Deployment Script for Trantech Bill Adv Send API
# ===================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_NAME="trantech-bill-adv-send-api"
COMPOSE_FILE="docker-compose.yml"
ENV_FILE=".env"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Trantech API Deployment Script       ${NC}"
echo -e "${BLUE}========================================${NC}"
echo

# ===================================================================
# FUNCTIONS
# ===================================================================

check_prerequisites() {
    echo -e "${YELLOW}🔍 Checking prerequisites...${NC}"
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}❌ Docker is not installed${NC}"
        exit 1
    fi
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        echo -e "${RED}❌ Docker Compose is not installed${NC}"
        exit 1
    fi
    
    # Check environment file
    if [ ! -f "$ENV_FILE" ]; then
        echo -e "${RED}❌ Environment file (.env) not found${NC}"
        echo -e "${YELLOW}Please copy .env.example to .env and configure it${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Prerequisites check passed${NC}"
}

backup_database() {
    echo -e "${YELLOW}💾 Creating database backup...${NC}"
    
    BACKUP_DIR="./backups"
    BACKUP_FILE="backup_$(date +%Y%m%d_%H%M%S).sql"
    
    mkdir -p "$BACKUP_DIR"
    
    # Check if MySQL container is running
    if docker-compose ps mysql | grep -q "Up"; then
        docker-compose exec -T mysql mysqldump \
            -u root -p"${DB_PASS}" \
            --all-databases \
            --single-transaction \
            --quick \
            --lock-tables=false > "$BACKUP_DIR/$BACKUP_FILE"
        
        gzip "$BACKUP_DIR/$BACKUP_FILE"
        echo -e "${GREEN}✅ Database backup created: $BACKUP_DIR/$BACKUP_FILE.gz${NC}"
    else
        echo -e "${YELLOW}⚠️ MySQL container not running, skipping backup${NC}"
    fi
}

pull_latest_images() {
    echo -e "${YELLOW}📦 Pulling latest Docker images...${NC}"
    docker-compose pull
    echo -e "${GREEN}✅ Images pulled successfully${NC}"
}

build_application() {
    echo -e "${YELLOW}🔨 Building application...${NC}"
    docker-compose build --no-cache api
    echo -e "${GREEN}✅ Application built successfully${NC}"
}

deploy_services() {
    echo -e "${YELLOW}🚀 Deploying services...${NC}"
    
    # Start infrastructure services first
    echo -e "${BLUE}Starting infrastructure services...${NC}"
    docker-compose up -d traefik mysql kong-database
    
    # Wait for database to be ready
    echo -e "${BLUE}Waiting for database to be ready...${NC}"
    sleep 30
    
    # Run Kong migrations
    echo -e "${BLUE}Running Kong migrations...${NC}"
    docker-compose up kong-migrations
    
    # Start remaining services
    echo -e "${BLUE}Starting application services...${NC}"
    docker-compose up -d
    
    echo -e "${GREEN}✅ Services deployed successfully${NC}"
}

initialize_kong() {
    echo -e "${YELLOW}⚙️ Initializing Kong API Gateway...${NC}"
    
    # Wait for Kong to be ready
    sleep 30
    
    # Make init script executable and run it
    chmod +x ./docker/kong/init-services.sh
    docker-compose exec kong sh -c "/etc/kong/init-services.sh"
    
    echo -e "${GREEN}✅ Kong initialized successfully${NC}"
}

verify_deployment() {
    echo -e "${YELLOW}🔍 Verifying deployment...${NC}"
    
    # Check services status
    echo -e "${BLUE}Service Status:${NC}"
    docker-compose ps
    
    # Test health endpoint
    echo -e "${BLUE}Testing health endpoint...${NC}"
    sleep 10
    
    if curl -f http://localhost:8000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Health check passed${NC}"
    else
        echo -e "${RED}❌ Health check failed${NC}"
        echo -e "${YELLOW}Checking API logs...${NC}"
        docker-compose logs api --tail=20
    fi
    
    # Display access URLs
    echo -e "${BLUE}Access URLs:${NC}"
    echo -e "${GREEN}API Gateway: http://localhost:8000${NC}"
    echo -e "${GREEN}Kong Admin: http://localhost:8001${NC}"
    echo -e "${GREEN}Konga UI: http://localhost:1337${NC}"
    echo -e "${GREEN}Grafana: http://localhost:3001${NC}"
    echo -e "${GREEN}Prometheus: http://localhost:9090${NC}"
}

cleanup_old_containers() {
    echo -e "${YELLOW}🧹 Cleaning up old containers and images...${NC}"
    
    # Remove stopped containers
    docker container prune -f
    
    # Remove unused images
    docker image prune -f
    
    # Remove unused volumes (be careful with this)
    # docker volume prune -f
    
    echo -e "${GREEN}✅ Cleanup completed${NC}"
}

# ===================================================================
# MAIN DEPLOYMENT PROCESS
# ===================================================================

main() {
    echo -e "${BLUE}Starting deployment process...${NC}"
    echo
    
    # Load environment variables
    source "$ENV_FILE"
    
    # Run deployment steps
    check_prerequisites
    echo
    
    # Ask for confirmation
    echo -e "${YELLOW}🚨 This will deploy the application to production.${NC}"
    read -p "Are you sure you want to continue? (y/N): " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Deployment cancelled${NC}"
        exit 0
    fi
    
    backup_database
    echo
    
    pull_latest_images
    echo
    
    build_application
    echo
    
    deploy_services
    echo
    
    initialize_kong
    echo
    
    verify_deployment
    echo
    
    cleanup_old_containers
    echo
    
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  🎉 Deployment completed successfully! ${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo
    echo -e "${BLUE}Next steps:${NC}"
    echo -e "1. Configure your DNS to point to this server"
    echo -e "2. Wait for SSL certificates to be issued (5-10 minutes)"
    echo -e "3. Test your API endpoints"
    echo -e "4. Monitor the application using Grafana dashboard"
    echo
}

# ===================================================================
# COMMAND LINE OPTIONS
# ===================================================================

case "${1:-deploy}" in
    "deploy")
        main
        ;;
    "backup")
        source "$ENV_FILE"
        backup_database
        ;;
    "verify")
        verify_deployment
        ;;
    "logs")
        docker-compose logs -f "${2:-api}"
        ;;
    "stop")
        echo -e "${YELLOW}Stopping all services...${NC}"
        docker-compose down
        echo -e "${GREEN}✅ All services stopped${NC}"
        ;;
    "restart")
        echo -e "${YELLOW}Restarting all services...${NC}"
        docker-compose restart
        echo -e "${GREEN}✅ All services restarted${NC}"
        ;;
    "status")
        docker-compose ps
        ;;
    *)
        echo "Usage: $0 {deploy|backup|verify|logs|stop|restart|status}"
        echo
        echo "Commands:"
        echo "  deploy  - Full deployment (default)"
        echo "  backup  - Create database backup"
        echo "  verify  - Verify deployment status"
        echo "  logs    - Show service logs (specify service name)"
        echo "  stop    - Stop all services"
        echo "  restart - Restart all services"
        echo "  status  - Show services status"
        exit 1
        ;;
esac