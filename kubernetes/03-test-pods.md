# Kubernetes Test Pods

Two helper functions I use to quickly spin up temporary pods for testing network connectivity and logging pipelines.

Both functions are available in [helpers.sh](helpers.sh).

## kcurler - Connectivity Testing

Creates a lightweight pod with curl installed. Useful for testing service connectivity, DNS, network policies, and internal or external endpoints from inside the cluster.

### Usage

```bash
# Create the pod
kcurler

# Create the pod in a specific namespace
kcurler -n cattle-system

# Open a shell
kx curler

# Test external connectivity
curl -I https://google.com

# Test an internal service
curl -v http://my-service:8080

# Test a service in another namespace
curl -v http://my-service.default.svc.cluster.local:8080
```
The container runs for 24 hours unless deleted earlier.

![Curler Pod](images/kcurler.png)

---

## klogger - Log Generation

Creates a BusyBox pod that continuously writes a custom message to stdout at a configurable interval. 

I use this to test log collection, ingestion, filtering, alerting, and event triggers without needing an actual application to generate logs.

### Usage

```bash
# Generate a message every 30 seconds
klogger "Test message"

# Generate a message every 5 seconds
klogger "Testing log ingestion" 5

# Simulate an application error
klogger "ERROR: Database connection failed" 5

# Generate structured JSON logs
klogger '{"level":"error","message":"Connection timeout"}' 5

# Generate logs in a specific namespace
klogger "Test message" 10 -n cattle-system

# Follow the generated logs
k logs -f logger

# Find the generated errors using klogcheck
klogcheck 1m
```
![Logging Pod](images/klogger.png)


## Logger and klogcheck working together

![Logging Pod and klogcheck](images/klogcheck%20and%20logger.png)
