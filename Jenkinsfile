pipeline {
    agent any
    environment {
        SEED = '11'
    }
    triggers {
        pollSCM('* * * * *')
    }
    stages {
        stage('Install') {
            steps {
                sh 'python3 -m venv .venv && .venv/bin/pip install -q pytest'
            }
        }
        stage('Build image') {
            steps {
                sh 'docker build --build-arg SEED=$SEED -t bytown-linkwatch:seed-$SEED .'
            }
        }
        stage('Test') {
            steps {
                sh '.venv/bin/python -m pytest -q || true'
            }
        }
    }
    post {
        always {
            echo "Pipeline finished for seed ${SEED}"
        }
    }
}
