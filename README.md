# Kubernetes-Notes-App
I'm creating a 3-tier notes app on Kubernetes minikube nodes that allows taking notes, persists them and allows search by title. Also, there is a backup job on the database that runs every few mins and creates snapshot files.

## Setup

1. Clone the repository `git clone https://github.com/roshinishetty/Kubernetes-Notes-App.git`
`cd Kubernetes-Notes-App`
2. Open Docker Desktop; Create and load images locally
`docker build -t flask-notes:v1.0 ./flask-notes`
`minikube image load flask-notes:v1.0`
`docker build -t notes-nginx:1.0 ./frontend-notes`
`minikube image load notes-nginx:1.0 `
3. Create Kubernetes components:
i. Create namespace - `kubectl create namespace notes`
`kubectl config set-context --current --namespace=notes`
ii. Deploy database tier - `kubectl create -f postgres/postgres-stateful.yaml -f postgres/postgres-service.yaml -f postgres/postgres-headless.yaml`
iii. Deploy application tier - `kubectl create -f api/api-deploy.yaml -f api/api-service.yaml`
iv. Deploy frontend tier - `kubectl create -f frontend/frontend-deploy.yaml -f frontend/frontend-service.yaml`
v. Deploy the CronJob - `kubectl create -f CronJob/backup-pvc.yaml -f CronJob/db_backup.yaml; kubectl create job --from=cronjob/db-backup backup-now;`
4. Verify all the components are running and port forward the frontend service endpoint - `kubectl get pods,svc,deploy,statefulset,jobs;kubectl port-forward svc/frontend 8080:80`
5. Find the app running at - http://localhost:8080/notes.


## Architecture

### Kubernetes Components

The bottom most tier is the PostgreSQL database that stores all the notes. This is a scablable single pod Stateful set, for the database needs state persistence and stable network identities. There are 2 services associated with this tier - a standard service that gives a single virtual IP and DNS name for load-balancing across pods. And a headless service for addressing it from outside this tier with stable network identities and is replication safe. 

The second tier is the application layer, that projects all the REST APIs for creating notes, search, delete and health check of the pods, along with the HTML. The Deployment creates multiple pods as replication is safe in the stateless application, where state is stored in the database tier.

The frontend tier exposes the static html page thorugh its port, and this deployment creates 2 pods.

## Verification Tests:
1. `kubectl get pods` shows 2 frontend, 2 API, and 1 postgres-0 pod, all Running.
2. You can add and list notes in the browser.
3. Persistence test: By deleting the single postgres pod, postgres-stateful-0, the app still runs and shows all the notes created earlier. The data still persists in the volume and is safely mounted to the new postgres pod.
4. Self healing test: Deleting the API pods, either 1, 2 or all 3 of them creates new pods immediately and the app keeps running. The downtime when all are deleted at once seems negligible here. 
5. Rollout test: Changing the API image tag to a broken version, and then `rollout undo` to a specific older revision brings the app back in working condition.
6. Scaling test: Scaling to N replicas of each tier, I see N endpoints for the service listed.
7. Service Discovery Test: API service is discoverable from other pods created within this namespace.


Some debugging tips I learnt:
1. If a service is not accessible by the next service calling it, check if its a DNS issue. If not, check if the IP and port are configured correctly. 
2. For StatefulSets, dont apply changes, rather replace them with new config files.


# Learnings:

## Ingress

1. Ingress exposes HTTP routes from outside the cluster to services within the cluster.
2. Ingress controller can be running in a different namespace, but ingress should run within the namespace of the services. Ingress controller being primarily used for load-balancing traffic.
3. In this app, ingress routes '/' to frontend service and '/notes' to api service.
4. Verified by exposing Ingress Controller port to a local port and running curl commands to test the rules.
5. Firstly if it doesn't work, verify if the ingress class is same for both the ingress and controller.
6. Then, check if curl commands are reaching the controller at least.
7. Find if the ingress is accepted by the controller through its logs.
8. Verify the configuration - available in a file at ingress controller.
`kubectl -n nginx-ingress exec deploy/nginx-ingress-controller -- \
  cat /etc/nginx/conf.d/notes-notes-ingress.conf`
9. If required, verify the services are running correctly by port-forwarding them to local and testing their endpoints.


## Network Policies

1. Network policies target the pods directly, not Deployments, StatefulSets or other entities, so labels should match.
2. These policies specify they block everything on respective ingress and egress connections, except ones that qualify the filters.
3. "To" port for both ingress and egress policies should always be the destination port. That is, for ingress, port of the same pod(s) and for egress, port of the destination pod(s).
4. "To" port can be a bit confusing if the port and targtPort are not same on a service. It should always be the targetPort, even if the pod is sending traffic to port. Because Kubernetes forwards it to targetPort.
5. Make sure to add CoreDNS in egress on backend services to resolve the naming.
6. Debugging by creating temporary pods with specific labels and targeting the ports helps in pinpointing the issue.
7. Network block always produces connection timeouts, connection refused, reset or no HTTP response only. 