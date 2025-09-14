#!/bin/bash

# Script para limpeza completa dos recursos do desafio

echo "🧹 Iniciando limpeza dos recursos do Desafio Kubernetes..."

# Remover todos os recursos aplicados
echo "🗑️ Removendo recursos Kubernetes..."

kubectl delete -f k8s/monitoring.yaml --ignore-not-found=true
kubectl delete -f k8s/hpa.yaml --ignore-not-found=true
kubectl delete -f k8s/network-policy.yaml --ignore-not-found=true
kubectl delete -f k8s/api-service.yaml --ignore-not-found=true
kubectl delete -f k8s/api-deployment.yaml --ignore-not-found=true
kubectl delete -f k8s/mysql-service.yaml --ignore-not-found=true
kubectl delete -f k8s/mysql-deployment.yaml --ignore-not-found=true
kubectl delete -f k8s/secrets.yaml --ignore-not-found=true
kubectl delete -f k8s/configmap.yaml --ignore-not-found=true
kubectl delete -f k8s/persistent-volume.yaml --ignore-not-found=true

# Remover namespaces (isso remove todos os recursos dentro deles)
echo "📁 Removendo namespaces..."
kubectl delete namespace desafio-api --ignore-not-found=true
kubectl delete namespace desafio-db --ignore-not-found=true

# Opcional: remover metrics server se foi instalado por este projeto
read -p "🤔 Deseja remover o Metrics Server? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    kubectl delete -f k8s/metrics-server.yaml --ignore-not-found=true
    echo "📊 Metrics Server removido"
fi

echo ""
echo "✅ Limpeza concluída!"
echo ""
echo "🔍 Verificando recursos restantes:"
kubectl get all --all-namespaces | grep -E "(desafio-api|desafio-db)" || echo "Nenhum recurso do desafio encontrado"

echo ""
echo "🎯 Para remover completamente o cluster:"
echo "Kind: kind delete cluster --name desafio-k8s"
echo "Minikube: minikube delete"
