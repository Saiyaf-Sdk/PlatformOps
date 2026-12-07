pipeline {

    agent { label 'rootless-docker' }
parameters {
        booleanParam(
            name: 'DEPLOY_TO_CLOUD',
            defaultValue: true,
            description: 'Deploy to AWS ECS after CI passes'
        )
    }
triggers {
    pollSCM('* * * * *')
}

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
JAVA_HOME = '/home/user/.local/platformops-jdk21'
        FRONTEND_DIR = 'Frontend'
        BACKEND_DIR  = 'Backend'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.SHORT_SHA = sh(
                        script: 'git rev-parse --short HEAD',
                        returnStdout: true
                    ).trim()

                    echo "Building Git commit: ${env.SHORT_SHA}"
                }
            }
        }

        stage('Environment Check') {
            steps {
                sh '''
                    echo "===== USER ====="
                    whoami

                    echo "===== GIT ====="
                    git --version

                    echo "===== JAVA ====="
                    java -version

                    echo "===== NODE ====="
                    node --version
                    npm --version

                    echo "===== DOCKER ====="
                    docker context show
                    docker info | grep -i rootless
                    docker --version

                    echo "===== COMPOSE ====="
                    docker compose version
                '''
            }
        }

        stage('Frontend Install') {
            steps {
                dir("${FRONTEND_DIR}") {
                    sh '''
                        if [ -f package-lock.json ]; then
                            npm ci
                        else
                            npm install
                        fi
                    '''
                }
            }
        }

        stage('Frontend Build') {
            steps {
                dir("${FRONTEND_DIR}") {
                    sh 'npm run build'
                }
            }
        }

        stage('Backend Test') {
            steps {
                dir("${BACKEND_DIR}") {
                    script {
                        if (fileExists('mvnw')) {
                            sh '''
                                chmod +x mvnw
                                ./mvnw -B clean test
                            '''
                        } else {
                            sh 'mvn -B clean test'
                        }
                    }
                }
            }
        }

        stage('Backend Package') {
            steps {
                dir("${BACKEND_DIR}") {
                    script {
                        if (fileExists('mvnw')) {
                            sh './mvnw -B package -DskipTests'
                        } else {
                            sh 'mvn -B package -DskipTests'
                        }
                    }
                }
            }
        }

        stage('Docker Compose Validate') {
            steps {
                sh 'docker compose config --quiet'
            }
        }

        stage('Build Frontend Docker Image') {
            steps {
                sh '''
                    docker build -f Frontend/Dockerfile.aws \
                    -t platformops-frontend:${SHORT_SHA} \
                    ./Frontend
                '''
            }
        }

        stage('Build Backend Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t platformops-backend:${SHORT_SHA} \
                    ./Backend
                '''
            }
        }

        stage('Verify Docker Images') {
            steps {
                sh '''
                    docker image inspect platformops-frontend:${SHORT_SHA}
                    docker image inspect platformops-backend:${SHORT_SHA}

                    echo "===== PLATFORMOPS IMAGES ====="
                    docker images | grep platformops
                '''
            }
        }

        stage('Deploy to AWS ECS') {
            when {
                expression { return params.DEPLOY_TO_CLOUD }
            }
            steps {
                sh 'bash scripts/deploy-aws.sh'
            }
        }

        stage('Publish to Docker Hub') {
            when {
                expression { return params.DEPLOY_TO_CLOUD }
            }
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu

                        TAG=$(cat "$HOME/.platformops-image-tag")
                        ECR="962465354377.dkr.ecr.ap-southeast-2.amazonaws.com"

                        printf '%s' "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USER" --password-stdin

                        trap 'docker logout >/dev/null 2>&1 || true' EXIT

                        docker tag "$ECR/platformops-frontend:$TAG" "$DOCKERHUB_USER/platformops-frontend:$TAG"

                        docker tag "$ECR/platformops-backend:$TAG" "$DOCKERHUB_USER/platformops-backend:$TAG"

                        docker push "$DOCKERHUB_USER/platformops-frontend:$TAG"

                        docker push "$DOCKERHUB_USER/platformops-backend:$TAG"

                        echo "PlatformOps images published to Docker Hub successfully."
                    '''
                }
            }
        }

    }

    post {

        success {
            echo '===================================='
            echo 'PLATFORMOPS PIPELINE SUCCESS'
            echo '===================================='
            echo "Git Commit: ${env.SHORT_SHA}"
            echo "Jenkins Build: ${env.BUILD_NUMBER}"
        }

        failure {
            echo '===================================='
            echo 'PLATFORMOPS PIPELINE FAILED'
            echo 'Check the failed stage above.'
            echo '===================================='
        }

        always {
            echo "Build Number: ${env.BUILD_NUMBER}"
        }
    }
}
