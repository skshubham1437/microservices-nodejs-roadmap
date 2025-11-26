# Week Template

**🎯 Goal:** {{WEEK_GOAL}}

**⏱️ Time:** 10-15 hours (2-3 hours/day)  
**📊 Difficulty:** ⭐⭐⭐ ({{DIFFICULTY_LEVEL}})

---

## 📚 Overview

{{WEEK_OVERVIEW}}

**Key Learning Outcomes:**
- {{OUTCOME_1}}
- {{OUTCOME_2}}
- {{OUTCOME_3}}

---

## 📅 Daily Breakdown

### Day 1 – {{DAY_1_TOPIC}} (2-3 hours)

**Learning Objectives:**
- {{OBJECTIVE_1}}
- {{OBJECTIVE_2}}
- {{OBJECTIVE_3}}

**Activities:**

📖 **Read:** (45 min)
- [{{RESOURCE_TITLE_1}}]({{RESOURCE_URL_1}})
- [{{RESOURCE_TITLE_2}}]({{RESOURCE_URL_2}})

🎥 **Watch:** (30 min)
- [{{VIDEO_TITLE_1}}]({{VIDEO_URL_1}})

🎯 **Task:** (60 min)
{{TASK_DESCRIPTION}}

```bash
# Example code or commands
{{CODE_EXAMPLE}}
```

💡 **Key Insight:** {{KEY_INSIGHT}}

---

### Day 2 – {{DAY_2_TOPIC}} (2-3 hours)

**Learning Objectives:**
- {{OBJECTIVE_1}}
- {{OBJECTIVE_2}}

**Activities:**

📖 **Read:** (45 min)
- [{{RESOURCE_TITLE}}]({{RESOURCE_URL}})

🎯 **Task:** (90 min)
{{TASK_DESCRIPTION}}

**Expected Outcome:**
{{EXPECTED_OUTCOME}}

---

### Day 3 – {{DAY_3_TOPIC}} (2-3 hours)

**Learning Objectives:**
- {{OBJECTIVE_1}}
- {{OBJECTIVE_2}}

**Activities:**

🎯 **Task:** (120 min)
{{TASK_DESCRIPTION}}

---

### Day 4 – {{DAY_4_TOPIC}} (2-3 hours)

**Learning Objectives:**
- {{OBJECTIVE_1}}
- {{OBJECTIVE_2}}

**Activities:**

🎯 **Task:** (120 min)
{{TASK_DESCRIPTION}}

---

### Day 5 – {{DAY_5_TOPIC}} (2-3 hours)

**Learning Objectives:**
- {{OBJECTIVE_1}}
- {{OBJECTIVE_2}}

**Activities:**

🎯 **Task:** (120 min)
{{TASK_DESCRIPTION}}

---

## 🎓 Week Summary

### What You Built
- {{DELIVERABLE_1}}
- {{DELIVERABLE_2}}
- {{DELIVERABLE_3}}

### Key Concepts Learned
1. **{{CONCEPT_1}}** - {{EXPLANATION_1}}
2. **{{CONCEPT_2}}** - {{EXPLANATION_2}}
3. **{{CONCEPT_3}}** - {{EXPLANATION_3}}

### Common Pitfalls
⚠️ **{{PITFALL_1}}**
- {{SOLUTION_1}}

⚠️ **{{PITFALL_2}}**
- {{SOLUTION_2}}

---

## ✅ Self-Assessment Checklist

Before moving to the next week, ensure you can:

- [ ] {{CHECKPOINT_1}}
- [ ] {{CHECKPOINT_2}}
- [ ] {{CHECKPOINT_3}}
- [ ] {{CHECKPOINT_4}}
- [ ] {{CHECKPOINT_5}}

---

## 📚 Additional Resources

**Essential:**
- [{{RESOURCE_TITLE}}]({{RESOURCE_URL}})

**Optional Deep Dive:**
- [{{RESOURCE_TITLE}}]({{RESOURCE_URL}})

**Community:**
- [{{COMMUNITY_TITLE}}]({{COMMUNITY_URL}})

---

## 🔗 Navigation

- [← Previous Week](./week{{PREV_WEEK_NUM}}.md)
- [↑ Back to Roadmap](../roadmap-overview.md)
- [Next Week →](./week{{NEXT_WEEK_NUM}}.md)

---

## 💬 Discussion & Help

Having trouble? Check out:
- [GitHub Discussions]({{DISCUSSION_URL}})
- [Community Discord]({{DISCORD_URL}})
- [Stack Overflow Tag]({{STACKOVERFLOW_TAG}})
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:15-alpine
    container_name: postgres-dev
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: microservices_dev
    ports:
      - "5432:5432"
    volumes:
      - postgres-data:/var/lib/postgresql/data
    networks:
      - microservices-network

  # Redis Cache
  redis:
    image: redis:7-alpine
    container_name: redis-dev
    ports:
      - "6379:6379"
    volumes:
      - redis-data:/data
    networks:
      - microservices-network

  # RabbitMQ Message Broker
  rabbitmq:
    image: rabbitmq:3-management-alpine
    container_name: rabbitmq-dev
    environment:
      RABBITMQ_DEFAULT_USER: admin
      RABBITMQ_DEFAULT_PASS: admin
    ports:
      - "5672:5672"   # AMQP port
      - "15672:15672" # Management UI
    volumes:
      - rabbitmq-data:/var/lib/rabbitmq
    networks:
      - microservices-network

  # MongoDB (Alternative to PostgreSQL)
  mongodb:
    image: mongo:7
    container_name: mongodb-dev
    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: admin
    ports:
      - "27017:27017"
    volumes:
      - mongodb-data:/data/db
    networks:
      - microservices-network

  # Kafka (Alternative to RabbitMQ)
  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    container_name: zookeeper-dev
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181
      ZOOKEEPER_TICK_TIME: 2000
    networks:
      - microservices-network

  kafka:
    image: confluentinc/cp-kafka:latest
    container_name: kafka-dev
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_BROKER_ID: 1
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1
    networks:
      - microservices-network

  # Prometheus (Monitoring)
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus-dev
    ports:
      - "9090:9090"
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus-data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
    networks:
      - microservices-network

  # Grafana (Visualization)
  grafana:
    image: grafana/grafana:latest
    container_name: grafana-dev
    ports:
      - "3001:3000"
    environment:
      GF_SECURITY_ADMIN_USER: admin
      GF_SECURITY_ADMIN_PASSWORD: admin
    volumes:
      - grafana-data:/var/lib/grafana
    depends_on:
      - prometheus
    networks:
      - microservices-network

  # Jaeger (Distributed Tracing)
  jaeger:
    image: jaegertracing/all-in-one:latest
    container_name: jaeger-dev
    ports:
      - "5775:5775/udp"
      - "6831:6831/udp"
      - "6832:6832/udp"
      - "5778:5778"
      - "16686:16686" # UI
      - "14268:14268"
      - "14250:14250"
      - "9411:9411"
    networks:
      - microservices-network

  # Elasticsearch (Logging)
  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.11.0
    container_name: elasticsearch-dev
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
      - "ES_JAVA_OPTS=-Xms512m -Xmx512m"
    ports:
      - "9200:9200"
    volumes:
      - elasticsearch-data:/usr/share/elasticsearch/data
    networks:
      - microservices-network

  # Kibana (Log Visualization)
  kibana:
    image: docker.elastic.co/kibana/kibana:8.11.0
    container_name: kibana-dev
    ports:
      - "5601:5601"
    environment:
      ELASTICSEARCH_HOSTS: http://elasticsearch:9200
    depends_on:
      - elasticsearch
    networks:
      - microservices-network

volumes:
  postgres-data:
  redis-data:
  rabbitmq-data:
  mongodb-data:
  prometheus-data:
  grafana-data:
  elasticsearch-data:

networks:
  microservices-network:
    driver: bridge

