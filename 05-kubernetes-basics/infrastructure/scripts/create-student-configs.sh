#!/bin/bash

# Create namespaces and kubeconfig files for students

set -e

cd "$(dirname "$0")/.."

# Get cluster credentials first
echo "Getting cluster credentials..."
GET_CREDS_CMD=$(terraform output -raw get_credentials_command 2>/dev/null)
if [ -z "$GET_CREDS_CMD" ]; then
  echo "Error: Could not get credentials command from terraform output"
  echo "Make sure terraform has been applied successfully"
  exit 1
fi

eval "$GET_CREDS_CMD"

# Verify kubectl access
if ! kubectl cluster-info &>/dev/null; then
  echo "Error: Cannot access cluster. Check your permissions."
  exit 1
fi

STUDENT_COUNT=$(terraform output -raw student_count 2>/dev/null || echo "10")
OUTPUT_DIR="./student-configs"

mkdir -p "$OUTPUT_DIR"

echo "Creating $STUDENT_COUNT student namespaces..."

for i in $(seq -w 1 $STUDENT_COUNT); do
  NAMESPACE="student-$i"

  echo "Creating namespace: $NAMESPACE"

  # Create namespace
  kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

  # Create service account
  kubectl create serviceaccount "$NAMESPACE-sa" -n "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

  # Create role binding (limited to namespace)
  cat <<EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: $NAMESPACE-admin
  namespace: $NAMESPACE
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
subjects:
- kind: ServiceAccount
  name: $NAMESPACE-sa
  namespace: $NAMESPACE
EOF

  # Create token for service account
  TOKEN=$(kubectl create token "$NAMESPACE-sa" -n "$NAMESPACE" --duration=24h)

  # Get cluster info
  CLUSTER_SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
  CLUSTER_CA=$(kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')

  # Create kubeconfig for student
  cat > "$OUTPUT_DIR/kubeconfig-$NAMESPACE.yaml" <<EOF
apiVersion: v1
kind: Config
clusters:
- cluster:
    certificate-authority-data: $CLUSTER_CA
    server: $CLUSTER_SERVER
  name: workshop-cluster
contexts:
- context:
    cluster: workshop-cluster
    namespace: $NAMESPACE
    user: $NAMESPACE-user
  name: $NAMESPACE
current-context: $NAMESPACE
users:
- name: $NAMESPACE-user
  user:
    token: $TOKEN
EOF

  echo "  Created: $OUTPUT_DIR/kubeconfig-$NAMESPACE.yaml"
done

echo ""
echo "=== Student Configs Created ==="
echo ""
echo "Distribute the files in $OUTPUT_DIR to students."
echo ""
echo "Student usage:"
echo "  export KUBECONFIG=\$PWD/kubeconfig-student-XX.yaml"
echo "  kubectl get pods"
