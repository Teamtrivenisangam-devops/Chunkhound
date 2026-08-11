pipeline {

    agent any

    environment {
        PATH = "${env.HOME}/.local/bin:${env.HOME}/.cargo/bin:${env.PATH}"

        STORAGE_ACCOUNT = 'chunkhoundartifacts01'
        STORAGE_CONTAINER = 'artifacts'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Setup') {
            steps {
                sh '''
                    echo "Python:"
                    python3 --version

                    echo "Installing uv..."
                    curl -LsSf https://astral.sh/uv/install.sh | sh

                    echo "Checking uv..."
                    uv --version

                    echo "Rust:"
                    cargo --version

                    echo "Maturin:"
                    maturin --version

                    echo "Installing project dependencies..."
                    uv sync --dev
                '''
            }
        }

        stage('Build Wheels') {
            steps {
                sh '''
                    rm -rf dist target/wheels
                    mkdir -p target/wheels

                    echo "Building Python wheel..."
                    uv build

                    echo "Building native Rust wheel..."
                    maturin build --release --out target/wheels/

                    echo "Built wheels:"
                    find dist target/wheels -name "*.whl" -exec ls -lh {} \\;
                '''
            }
        }

        stage('Run Tests') {
            steps {
                sh '''
                    echo "Running tests..."
                    uv run pytest --ignore=tests/site -v
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQubeServer') {
                    sh '''
                        echo "Running SonarQube analysis..."

                        sonar-scanner \
                            -Dsonar.projectKey=chunkhound \
                            -Dsonar.projectName=ChunkHound \
                            -Dsonar.sources=. \
                            -Dsonar.host.url="$SONAR_HOST_URL"
                    '''
                }
            }
        }

        stage('Archive Wheels') {
            steps {
                archiveArtifacts(
                    artifacts: 'dist/*.whl,target/wheels/*.whl',
                    fingerprint: true
                )
            }
        }

        stage('Upload Wheels to Azure Blob') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'chunkhound-storage-key',
                        variable: 'STORAGE_KEY'
                    )
                ]) {
                    sh '''
                        echo "Uploading wheels to Azure Blob..."

                        for file in dist/*.whl target/wheels/*.whl
                        do
                            echo "Uploading: $(basename "$file")"

                            az storage blob upload \
                                --account-name "$STORAGE_ACCOUNT" \
                                --account-key "$STORAGE_KEY" \
                                --container-name "$STORAGE_CONTAINER" \
                                --name "$(basename "$file")" \
                                --file "$file" \
                                --overwrite
                        done

                        echo "All wheels uploaded successfully."
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'ChunkHound CI completed successfully.'
        }

        failure {
            echo 'ChunkHound CI failed.'
        }
    }
}

