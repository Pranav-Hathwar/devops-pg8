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
k apply -n devops-pg8 -f nodejs-configmap.yaml
k apply -n devops-pg8 -f nodejs-pod.yaml
k wait -n devops-pg8 --for=condition=Ready pod/program-8 --timeout=600s
k get service -n devops-pg8 program-8 >/dev/null 2>&1 || k expose -n devops-pg8 pod program-8 --type=NodePort --port=3000
k get -n devops-pg8 pods
url=$(minikube service program-8 -n devops-pg8 --url)
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "$url" 2>/dev/null
echo
echo "Program 8 is running at $url"
echo "Remove it with: minikube kubectl -- delete namespace devops-pg8"
)
