#!/bin/bash

# Script para simular carga na API e testar o HPA

echo "Iniciando teste de carga na API..."

# Função para fazer requisições
make_requests() {
    local endpoint=$1
    local count=$2
    
    for i in $(seq 1 $count); do
        curl -s -X POST http://localhost:30080/dados \
             -H "Content-Type: application/json" \
             -d '{"nome":"Usuario'$i'","email":"user'$i'@test.com"}' > /dev/null &
    done
}

# Fazer requisições em paralelo para gerar carga
echo "Fazendo 100 requisições simultâneas..."
make_requests "/dados" 100

# Aguardar um pouco
sleep 5

# Fazer mais requisições
echo "Fazendo mais 100 requisições..."
make_requests "/dados" 100

# Aguardar finalização
wait

echo "Teste de carga concluído!"
echo "Verifique o HPA com: kubectl get hpa -n desafio-api"
echo "Verifique os pods com: kubectl get pods -n desafio-api"
