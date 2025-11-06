# Trantech Bill Adv Send API - Full Stack Enterprise System

```
trantech_api/
├── README.md                          # Project overview and quick start
├── SRS_DOCUMENT.md                   # Software Requirements Specification
├── AI_WORKFLOW.md                    # AI development workflow guide
├── git-quick.sh                      # Quick Git commands script
├── .gitignore                        # Git ignore rules
├── .env.example                      # Environment variables template
├── .env                              # Environment variables (excluded)
├── package.json                      # Node.js dependencies
├── Dockerfile                        # Docker build configuration
├── docker-compose.yml                # Production compose file
├── docker-compose.dev.yml            # Development compose file
├── 
├── src/                              # Application source code
│   ├── server.js                     # Main application entry point
│   ├── app.js                        # Express application setup
│   ├── routes/                       # API route definitions
│   │   ├── index.js                  # Route aggregator
│   │   ├── auth.js                   # Authentication routes
│   │   └── billAdvSend.js            # Bill Adv Send CRUD routes
│   ├── middleware/                   # Express middleware
│   │   ├── auth.js                   # JWT authentication middleware
│   │   ├── cors.js                   # CORS configuration
│   │   ├── validation.js             # Input validation middleware
│   │   └── errorHandler.js           # Global error handling
│   ├── services/                     # Business logic services
│   │   ├── authService.js            # Authentication business logic
│   │   ├── billAdvSendService.js     # Bill Adv Send business logic
│   │   └── notificationService.js    # LINE/Slack notifications
│   ├── models/                       # Database models
│   │   ├── database.js               # Database connection setup
│   │   ├── User.js                   # User model
│   │   └── BillAdvSend.js            # Bill Adv Send model
│   └── utils/                        # Utility functions
│       ├── logger.js                 # Winston logger configuration
│       ├── validators.js             # Input validation rules
│       └── helpers.js                # General helper functions
│
├── config/                           # Configuration files
│   ├── database.js                   # Database configuration
│   ├── jwt.js                        # JWT configuration
│   └── app.js                        # Application configuration
│
├── sql/                              # Database scripts
│   ├── init/                         # Database initialization
│   │   ├── 01_create_databases.sql   # Create databases
│   │   ├── 02_create_tables.sql      # Create tables
│   │   ├── 03_create_indexes.sql     # Create indexes
│   │   ├── 04_create_procedures.sql  # Create stored procedures
│   │   └── 05_insert_default_data.sql # Insert default data
│   ├── migrations/                   # Database migrations
│   └── samples/                      # Sample data and queries
│       ├── sample_data.sql           # Sample records
│       └── test_queries.sql          # Test queries
│
├── docker/                           # Docker related files
│   ├── kong/                         # Kong API Gateway
│   │   ├── Dockerfile                # Kong custom image
│   │   ├── kong.conf                 # Kong configuration
│   │   └── init-services.sh          # Kong initialization script
│   ├── traefik/                      # Traefik reverse proxy
│   │   ├── traefik.yml               # Traefik configuration
│   │   └── acme.json                 # SSL certificate storage
│   ├── grafana/                      # Grafana monitoring
│   │   ├── Dockerfile                # Grafana custom image
│   │   ├── grafana.ini               # Grafana configuration
│   │   └── dashboards/               # Pre-built dashboards
│   │       ├── api-performance.json  # API performance dashboard
│   │       ├── database-metrics.json # Database metrics dashboard
│   │       └── system-overview.json  # System overview dashboard
│   └── prometheus/                   # Prometheus monitoring
│       ├── prometheus.yml            # Prometheus configuration
│       └── rules/                    # Alert rules
│
├── docs/                             # Documentation
│   ├── api/                          # API documentation
│   │   ├── swagger.yml               # OpenAPI/Swagger specification
│   │   └── postman/                  # Postman collections
│   │       ├── collection.json       # API collection
│   │       └── environment.json      # Environment variables
│   ├── architecture/                 # Architecture documentation
│   │   ├── system-design.md          # System design document
│   │   ├── database-schema.md        # Database schema documentation
│   │   └── security-guidelines.md    # Security guidelines
│   └── deployment/                   # Deployment documentation
│       ├── production-guide.md       # Production deployment guide
│       ├── staging-guide.md          # Staging deployment guide
│       └── troubleshooting.md        # Troubleshooting guide
│
├── tests/                            # Test suites
│   ├── unit/                         # Unit tests
│   │   ├── auth.test.js              # Authentication tests
│   │   ├── billAdvSend.test.js       # Bill Adv Send tests
│   │   └── helpers.test.js           # Helper function tests
│   ├── integration/                  # Integration tests
│   │   ├── api.test.js               # API endpoint tests
│   │   ├── database.test.js          # Database integration tests
│   │   └── auth-flow.test.js         # Authentication flow tests
│   ├── load/                         # Load testing
│   │   ├── k6-script.js              # k6 load test script
│   │   └── artillery-config.yml      # Artillery load test config
│   ├── fixtures/                     # Test data
│   │   ├── users.json                # Test user data
│   │   └── billAdvSend.json          # Test bill data
│   └── setup/                        # Test setup
│       ├── jest.config.js            # Jest configuration
│       └── test-database.js          # Test database setup
│
├── monitoring/                       # Monitoring configuration
│   ├── grafana/                      # Grafana setup
│   │   ├── datasources/              # Data source configurations
│   │   │   └── prometheus.yml        # Prometheus datasource
│   │   ├── dashboards/               # Dashboard definitions
│   │   └── provisioning/             # Grafana provisioning
│   ├── prometheus/                   # Prometheus setup
│   │   ├── rules/                    # Alert rules
│   │   │   ├── api-alerts.yml        # API alert rules
│   │   │   └── system-alerts.yml     # System alert rules
│   │   └── targets/                  # Scrape targets
│   └── logs/                         # Log configuration
│       └── winston.config.js         # Winston log configuration
│
├── scripts/                          # Utility scripts
│   ├── deploy.sh                     # Deployment script
│   ├── backup.sh                     # Database backup script
│   ├── restore.sh                    # Database restore script
│   ├── health-check.sh               # Health check script
│   └── performance-test.sh           # Performance testing script
│
├── .github/                          # GitHub workflows
│   └── workflows/                    # CI/CD workflows
│       ├── ci.yml                    # Continuous Integration
│       ├── cd.yml                    # Continuous Deployment
│       └── security-scan.yml         # Security scanning
│
└── logs/                             # Application logs (excluded)
    ├── application.log               # Application logs
    ├── access.log                    # Access logs
    ├── error.log                     # Error logs
    └── audit.log                     # Audit logs
```

## Key Files Description

### Core Application
- **src/server.js**: Main entry point, starts the Express server
- **src/app.js**: Express application setup with middleware configuration
- **src/routes/**: RESTful API endpoints following OpenAPI specification
- **src/middleware/**: Reusable middleware for authentication, validation, etc.
- **src/services/**: Business logic layer, separated from route handlers

### Database & Configuration
- **sql/init/**: Complete database setup scripts with proper indexing
- **config/**: Environment-specific configurations for database, JWT, etc.
- **src/models/**: Database connection pooling and query builders

### Docker & Infrastructure
- **docker-compose.yml**: Production-ready multi-service setup
- **docker/**: Service-specific configurations for Kong, Traefik, Grafana
- **monitoring/**: Complete monitoring stack with Prometheus + Grafana

### Documentation & Testing
- **docs/api/swagger.yml**: Complete OpenAPI 3.0 specification
- **tests/**: Comprehensive test suites (unit, integration, load testing)
- **SRS_DOCUMENT.md**: Complete Software Requirements Specification

### DevOps & Deployment
- **scripts/**: Production deployment and maintenance scripts
- **.github/workflows/**: CI/CD pipelines with automated testing
- **git-quick.sh**: Quick development workflow commands

## Technology Stack Features

### Production-Ready Components
- **API Gateway**: Kong OSS with rate limiting, CORS, authentication
- **Reverse Proxy**: Traefik with automatic SSL/TLS certificate management
- **Monitoring**: Prometheus metrics + Grafana dashboards + Winston logging
- **Database**: MySQL 8.0 with optimized indexes and stored procedures
- **Security**: JWT authentication, role-based access control, input validation

### Development Features
- **Hot Reload**: Development mode with automatic restart
- **Version Control**: Git integration with quick commands
- **Testing**: Jest unit tests, integration tests, load testing with k6
- **Documentation**: Auto-generated API docs, comprehensive SRS document
- **Code Quality**: ESLint, Prettier, security scanning

This structure provides a complete enterprise-grade API system that can be deployed to production immediately while supporting rapid development and maintenance workflows.