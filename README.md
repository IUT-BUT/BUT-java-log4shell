# BUT-java-log4shell
Atelier CI/CD



```bash
docker build -t log4shell .
docker run -d --name log4shell -p 18090:8080 log4shell
curl localhost:18090/version
```

