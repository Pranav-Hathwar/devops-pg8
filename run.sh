(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg8" ]; then
  [ -d devops-pg8 ] || git clone https://github.com/Pranav-Hathwar/devops-pg8.git
  cd devops-pg8
fi
k() { minikube kubectl -- "$@"; }
minikube status >/dev/null 2>&1 || minikube start --driver=docker
minikube status
k get namespace devops-pg8 >/dev/null 2>&1 || k create namespace devops-pg8
until k get serviceaccount default -n devops-pg8 >/dev/null 2>&1; do sleep 1; done
k apply -n devops-pg8 -f python-configmap.yaml
k apply -n devops-pg8 -f python-pod.yaml
k wait -n devops-pg8 --for=condition=Ready pod/program-8 --timeout=900s
k get -n devops-pg8 pods
port=3000
while ss -ltn | grep -q ":$port "; do port=$((port+1)); done
echo "Remove it later with: minikube kubectl -- delete namespace devops-pg8"
echo "Starting port forwarding, press Ctrl+C to stop it"
( out=$(curl -sS --retry 20 --retry-delay 1 --retry-all-errors "http://localhost:$port" 2>/dev/null); echo "$out"; echo "Program 8 is running at http://localhost:$port" ) &
k port-forward -n devops-pg8 pod/program-8 "$port:3000"
)
