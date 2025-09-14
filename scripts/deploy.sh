#!/bin/bash

# Script de implantação automatizada para o desafio Kubernetes

set -e

echo "🚀 Iniciando implantação do Desafio Kubernetes..."

# Verificar se kubectl está disponível
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl não encontrado. Por favor, instale o kubectl."
    exit 1
fi

# Verificar se o cluster está acessível
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cluster Kubernetes não acessível. Verifique sua configuração."
    exit 1
fi

echo "✅ Cluster Kubernetes detectado"

# Função para aguardar pods ficarem prontos
wait_for_pods() {
    local namespace=$1
    local label=$2
    local timeout=${3:-300}
    
    echo "⏳ Aguardando pods com label $label no namespace $namespace ficarem prontos..."
    kubectl wait --for=condition=ready pod -l $label -n $namespace --timeout=${timeout}s
}

# 1. Criar namespaces
echo "📁 Criando namespaces..."
kubectl apply -f k8s/namespaces.yaml

# 2. Configurar armazenamento persistente
echo "💾 Configurando armazenamento persistente..."
kubectl apply -f k8s/persistent-volume.yaml

# 3. Aplicar configurações e secrets
echo "🔧 Aplicando configurações e secrets..."
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secrets.yaml

# 4. Implantar o banco de dados
echo "🗄️ Implantando MySQL..."
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/mysql-service.yaml

# Aguardar MySQL ficar pronto
wait_for_pods "desafio-db" "app=mysql"

# 5. Implantar a API
echo "🌐 Implantando API..."
kubectl apply -f k8s/api-deployment.yaml
kubectl apply -f k8s/api-service.yaml

# Aguardar API ficar pronta
wait_for_pods "desafio-api" "app=api"

# 6. Configurar políticas de rede
echo "🔒 Configurando políticas de rede..."
kubectl apply -f k8s/network-policy.yaml

# 7. Verificar se metrics server já existe
echo "📊 Configurando Metrics Server..."
if ! kubectl get deployment metrics-server -n kube-system &> /dev/null; then
    kubectl apply -f k8s/metrics-server.yaml
    echo "⏳ Aguardando Metrics Server ficar pronto..."
    sleep 30
else
    echo "✅ Metrics Server já está instalado"
fi

# 8. Configurar HPA
echo "📈 Configurando HPA..."
kubectl apply -f k8s/hpa.yaml

# 9. Aplicar configurações de monitoramento
echo "🔍 Configurando monitoramento..."
kubectl apply -f k8s/monitoring.yaml

echo ""
echo "🎉 Implantação concluída com sucesso!"
echo ""
echo "📋 Status dos recursos:"
echo "======================"

# Mostrar status dos pods
echo "Pods na namespace desafio-api:"
kubectl get pods -n desafio-api

echo ""
echo "Pods na namespace desafio-db:"
kubectl get pods -n desafio-db

echo ""
echo "Services:"
kubectl get svc -n desafio-api
kubectl get svc -n desafio-db

echo ""
echo "HPA:"
kubectl get hpa -n desafio-api

echo ""
echo "🧪 Para testar a aplicação:"
echo "=========================="
echo "1. Port-forward: kubectl port-forward -n desafio-api svc/api-service 8080:80"
echo "2. Teste status: curl http://localhost:8080/status"
echo "3. Inserir dados: curl -X POST http://localhost:8080/dados -H 'Content-Type: application/json' -d '{\"nome\":\"Teste\",\"email\":\"teste@example.com\"}'"
echo "4. Listar dados: curl http://localhost:8080/dados"
echo ""
echo "🔥 Para teste de carga: ./scripts/load-test.sh"
echo ""
echo "✅ Implantação finalizada!"
