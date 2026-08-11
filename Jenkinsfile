pipeline {

    agent any

    environment {
        PATH = "${env.HOME}/.cargo/bin:${env.HOME}/.local/bin:${env.PATH}"

        STORAGE_ACCOUNT = 'chunkhoundartifacts01'
        STORAGE_CONTAINER = 'artifacts'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Check Python') {
            steps {
                sh '''
                    python3 --version
                '''
            }
        }

        stage('Install uv') {
            steps {
                sh '''
                    curl -LsSf https://astral.sh/uv/install.sh | sh
                    export PATH="$HOME/.local/bin:$PATH"
                    uv --version
                '''
            }
        }

        stage('Install Rust and Maturin') {
            steps {
                sh '''
                    . "$HOME/.cargo/env"
                    cargo --version
                    maturin --version
                '''
            }
        }

        stage('Install Dependencies') {
            steps {
                sh '''
                    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
                    uv sync --dev
                '''
            }
        }

        stage('Build Python Wheel') {
            steps {
                sh '''
                    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

                    rm -rf dist target/wheels
                    mkdir -p target/wheels

                    uv build
                '''
            }
        }

        stage('Build Native Rust Wheel') {
            steps {
                sh '''
                    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

                    maturin build \
                        --release \
                        --out target/wheels/
                '''
            }
        }

        stage('Run Tests') {
            steps {
                sh '''
                    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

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

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Show Artifacts') {
            steps {
                sh '''
                    echo "Python wheel:"
                    ls -lh dist/*.whl

                    echo "Native Rust wheel:"
                    ls -lh target/wheels/*.whl
                '''
            }
        }

        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'dist/*.whl,target/wheels/*.whl',
                                 fingerprint: true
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
                        echo "Uploading Python wheel..."

                        for file in dist/*.whl; do
                            az storage blob upload \
                                --account-name "$STORAGE_ACCOUNT" \
                                --account-key "$STORAGE_KEY" \
                                --container-name "$STORAGE_CONTAINER" \
                                --name "$(basename "$file")" \
                                --file "$file" \
                                --overwrite
                        done

                        echo "Uploading Native Rust wheel..."

                        for file in target/wheels/*.whl; do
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
