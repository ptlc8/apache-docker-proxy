pipeline {
    agent any

    parameters {
        string(name: 'TOPDOMAIN', defaultValue: params.TOPDOMAIN ?: null, description: 'Top level domain')
        string(name: 'HTTP_PORT', defaultValue: params.HTTP_PORT ?: null, description: 'Port to listen on')
        string(name: 'HTTPS_PORT', defaultValue: params.HTTPS_PORT ?: null, description: 'Port to listen on for HTTPS')
        string(name: 'HTDOCS_DIRECTORY', defaultValue: params.HTDOCS_DIRECTORY ?: null, description: 'Directory to serve files from')
        string(name: 'DEFAULT_REDIRECT_TO_TOPDOMAIN', defaultValue: params.DEFAULT_REDIRECT_TO_TOPDOMAIN ?: null, description: 'Redirect other domains to top domain')
        string(name: 'REDIRECT_TO_SECURE', defaultValue: params.REDIRECT_TO_SECURE ?: null, description: 'Redirect to secure protocol')
        string(name: 'IGNORE_PATHS', defaultValue: params.IGNORE_PATHS ?: null, description: 'Paths to ignore when proxying on top domain')
        string(name: 'ACME_EMAIL', defaultValue: params.ACME_EMAIL ?: null, description: 'Contact email for certificates, enables HTTPS')
        string(name: 'ACME_CA', defaultValue: params.ACME_CA ?: null, description: 'Certificate authority')
        text(name: 'CUSTOM_CONFIG', defaultValue: params.CUSTOM_CONFIG ?: null, description: 'Custom Apache HTTPd configuration')
    }

    stages {
        stage('Build') {
            steps {
                sh 'docker compose build'
            }
        }
        stage('Deploy') {
            steps {
                sh 'docker compose up -d --remove-orphans'
            }
        }
    }
}
