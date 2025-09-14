# Desafio: Implantação de uma API e Banco de Dados no Kubernetes

Este projeto implementa uma solução completa para o desafio de implantação de uma API Node.js conectada a um banco de dados MySQL no Kubernetes, incluindo configurações de alta disponibilidade, escalonamento automático e observabilidade.

## 📋 Estrutura do Projeto

\`\`\`
├── api/
│   ├── server.js          # Aplicação Node.js/Express
│   ├── package.json       # Dependências da API
│   └── Dockerfile         # Container da API
├── k8s/
│   ├── namespaces.yaml    # Namespaces para API e DB
│   ├── persistent-volume.yaml # PV e PVC para MySQL
│   ├── configmap.yaml     # Configurações da API
│   ├── secrets.yaml       # Credenciais do banco
│   ├── mysql-deployment.yaml # Deployment do MySQL
│   ├── mysql-service.yaml # Service do MySQL
│   ├── api-deployment.yaml # Deployment da API
│   ├── api-service.yaml   # Services da API
│   ├── network-policy.yaml # Políticas de rede
│   ├── hpa.yaml          # Horizontal Pod Autoscaler
│   ├── metrics-server.yaml # Metrics Server
│   └── monitoring.yaml    # Configurações de monitoramento
├── scripts/
│   └── load-test.sh      # Script de teste de carga
└── README.md
\`\`\`

## 🚀 Pré-requisitos

- Docker instalado
- Kubernetes cluster local (Kind, Minikube ou Docker Desktop)
- kubectl configurado
- Git (para clonar o repositório)

## 📦 Configuração do Ambiente

### 1. Configurar o Cluster Kubernetes

#### Usando Kind:
\`\`\`bash
# Instalar Kind (se não estiver instalado)
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind

# Criar cluster
kind create cluster --name desafio-k8s
\`\`\`

#### Usando Minikube:
\`\`\`bash
# Iniciar Minikube
minikube start --driver=docker
\`\`\`

### 2. Construir a Imagem da API

\`\`\`bash
# Navegar para o diretório da API
cd api/

# Construir a imagem Docker
docker build -t desafio-api:latest .

# Para Kind, carregar a imagem no cluster
kind load docker-image desafio-api:latest --name desafio-k8s

# Para Minikube, usar o daemon Docker do Minikube
eval $(minikube docker-env)
docker build -t desafio-api:latest .
\`\`\`

## 🛠️ Implantação

### 1. Aplicar os Recursos Kubernetes

Execute os comandos na seguinte ordem:

\`\`\`bash
# 1. Criar namespaces
kubectl apply -f k8s/namespaces.yaml

# 2. Configurar armazenamento persistente
kubectl apply -f k8s/persistent-volume.yaml

# 3. Aplicar configurações e secrets
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secrets.yaml

# 4. Implantar o banco de dados
kubectl apply -f k8s/mysql-deployment.yaml
kubectl apply -f k8s/mysql-service.yaml

# 5. Aguardar o MySQL estar pronto
kubectl wait --for=condition=ready pod -l app=mysql -n desafio-db --timeout=300s

# 6. Implantar a API
kubectl apply -f k8s/api-deployment.yaml
kubectl apply -f k8s/api-service.yaml

# 7. Configurar políticas de rede
kubectl apply -f k8s/network-policy.yaml

# 8. Configurar metrics server (se não estiver instalado)
kubectl apply -f k8s/metrics-server.yaml

# 9. Configurar HPA
kubectl apply -f k8s/hpa.yaml

# 10. Aplicar configurações de monitoramento
kubectl apply -f k8s/monitoring.yaml
\`\`\`

### 2. Verificar a Implantação

\`\`\`bash
# Verificar status dos pods
kubectl get pods -n desafio-api
kubectl get pods -n desafio-db

# Verificar services
kubectl get svc -n desafio-api
kubectl get svc -n desafio-db

# Verificar HPA
kubectl get hpa -n desafio-api

# Verificar PVC
kubectl get pvc -n desafio-db
\`\`\`

## 🧪 Testes de Integração

### 1. Teste de Conectividade

\`\`\`bash
# Port-forward para acessar a API localmente
kubectl port-forward -n desafio-api svc/api-service 8080:80

# Em outro terminal, testar o endpoint de status
curl http://localhost:8080/status
\`\`\`

### 2. Teste de Inserção de Dados

\`\`\`bash
# Inserir dados via API
curl -X POST http://localhost:8080/dados \
  -H "Content-Type: application/json" \
  -d '{"nome":"João Silva","email":"joao@example.com"}'

# Listar dados inseridos
curl http://localhost:8080/dados
\`\`\`

### 3. Acesso via NodePort (Desafio Adicional)

\`\`\`bash
# Para Minikube, obter a URL do service
minikube service api-nodeport -n desafio-api --url

# Para Kind, fazer port-forward do NodePort
kubectl port-forward -n desafio-api svc/api-nodeport 30080:3000

# Testar via NodePort
curl http://localhost:30080/status
\`\`\`

## 📊 Monitoramento e Observabilidade

### 1. Verificar Logs

\`\`\`bash
# Logs da API
kubectl logs -n desafio-api deployment/api-deployment -f

# Logs do MySQL
kubectl logs -n desafio-db deployment/mysql-deployment -f
\`\`\`

### 2. Métricas de Recursos

\`\`\`bash
# Métricas dos pods
kubectl top pods -n desafio-api
kubectl top pods -n desafio-db

# Métricas dos nodes
kubectl top nodes
\`\`\`

### 3. Status do HPA

\`\`\`bash
# Verificar status do HPA
kubectl describe hpa api-hpa -n desafio-api

# Monitorar escalonamento em tempo real
watch kubectl get hpa -n desafio-api
\`\`\`

## 🔥 Teste de Carga e HPA

### 1. Executar Teste de Carga

\`\`\`bash
# Dar permissão de execução ao script
chmod +x scripts/load-test.sh

# Executar teste de carga
./scripts/load-test.sh
\`\`\`

### 2. Monitorar Escalonamento

\`\`\`bash
# Em terminais separados, monitorar:

# Terminal 1: HPA
watch kubectl get hpa -n desafio-api

# Terminal 2: Pods
watch kubectl get pods -n desafio-api

# Terminal 3: Métricas
watch kubectl top pods -n desafio-api
\`\`\`

## 🔧 Comandos Úteis

### Debugging

\`\`\`bash
# Descrever recursos para debugging
kubectl describe pod <pod-name> -n <namespace>
kubectl describe hpa api-hpa -n desafio-api

# Executar comandos dentro dos pods
kubectl exec -it -n desafio-api deployment/api-deployment -- /bin/sh
kubectl exec -it -n desafio-db deployment/mysql-deployment -- mysql -u root -p

# Verificar eventos do cluster
kubectl get events --sort-by=.metadata.creationTimestamp
\`\`\`

### Limpeza

\`\`\`bash
# Remover todos os recursos
kubectl delete -f k8s/
kubectl delete namespace desafio-api desafio-db

# Remover cluster Kind
kind delete cluster --name desafio-k8s

# Parar Minikube
minikube stop
\`\`\`

## 📋 Recursos Implementados

### ✅ Requisitos Obrigatórios

- [x] Cluster Kubernetes local (Kind/Minikube)
- [x] Namespaces separados (`desafio-api` e `desafio-db`)
- [x] Deployment da API com 1 réplica inicial
- [x] Deployment do MySQL com 1 réplica
- [x] Liveness e Readiness Probes na API
- [x] Secrets para credenciais do banco
- [x] Service ClusterIP para MySQL
- [x] Service ClusterIP para API
- [x] Persistent Volume e PVC para MySQL
- [x] ConfigMap para configurações da API
- [x] HPA configurado (50-80% CPU)
- [x] Metrics Server habilitado
- [x] Endpoints de teste (`/status`, `/dados`)
- [x] Observabilidade com logs e métricas

### ✅ Desafios Adicionais

- [x] Service NodePort para acesso externo
- [x] Usuários e permissões específicas no MySQL
- [x] Script de teste de carga para validar HPA
- [x] Endpoint para listar dados (`GET /dados`)
- [x] Rolling Update configurado no Deployment
- [x] Network Policies para segurança
- [x] Health checks no Dockerfile
- [x] Configurações de recursos (requests/limits)

## 🔒 Credenciais Padrão

**MySQL:**
- Root Password: `rootpassword`
- Database: `desafio_db`
- User: `apiuser`
- Password: `apipassword`

**Nota:** Em produção, use secrets mais seguros e gerados aleatoriamente.

## 🐛 Troubleshooting

### Problemas Comuns

1. **Pods ficam em Pending:**
   - Verificar se o PV foi criado corretamente
   - Verificar recursos disponíveis no cluster

2. **API não conecta ao MySQL:**
   - Verificar se o MySQL está ready
   - Verificar configurações de rede e DNS
   - Verificar secrets e configmaps

3. **HPA não funciona:**
   - Verificar se o Metrics Server está rodando
   - Verificar se os recursos requests estão definidos
   - Aguardar alguns minutos para coleta de métricas

4. **Imagem não encontrada:**
   - Para Kind: `kind load docker-image desafio-api:latest`
   - Para Minikube: usar `eval $(minikube docker-env)`

## 📚 Referências

- [Documentação Kubernetes](https://kubernetes.io/docs/)
- [Horizontal Pod Autoscaler](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)
- [Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)

---

**Desenvolvido para o Desafio Kubernetes - Implantação de API e Banco de Dados**
