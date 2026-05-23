# DaaS — Downtime as a Service

A Gleam learning project. Inspired by the huge corporations that sell DaaS: **Downtime as a Service**.

Have you ever needed a creative, believable, and utterly absurd excuse for why your service is down? Look no further. DaaS provides enterprise-grade downtime explanations with five nines of absurdity.

## The Pitch

Every response is HTTP **500 Internal Server Error** — because the service itself is down. It's downtime all the way down.

## API

All responses are served with a strict uptime of 0%.

| Route | Description |
|---|---|
| `GET /api/random` | A completely random downtime excuse from any category |
| `GET /api/random/<category>` | A random excuse from a specific category |
| `GET /api/reasons` | List all downtime categories and their excuses |
| `GET /api/reasons/<category>/<index>` | A specific excuse by index |

### Categories

- `infrastructure-failure` — Data centers, hardware, and physical disasters
- `resource-exhaustion` — Memory leaks, infinite loops, and full disks
- `upstream-and-dependency-failures` — Third-party APIs, databases, and microservices with attitude problems
- `software-bugs-and-bad-deployments` — Typos, copy-paste errors, and questionable life choices
- `security-and-traffic-surges` — DDoS attacks from smart-toothbrushes and influencer mishaps

## Running

```sh
gleam run
```

The server starts on port 8000. Try it:

```sh
curl http://localhost:8000/api/random
# => {"category":"Resource Exhaustion","key":"resource-exhaustion","number":42,"reason":"A recursive function calculated the exact meaning of life and ran out of RAM at step 42"}
```

## Why?

Because every real outage deserves a better origin story.
