# College Admission Query Assistant

LIVE-STREAMING : http://16.178.208.53/
A serverless keyword-based query router. It cleans a student's question, matches it
against curated keywords in DynamoDB, returns a predefined answer, and logs
unanswered questions, match counts and latency in CloudWatch.

## Architecture

```
Browser -> EC2 (web page) -> Lambda Function URL -> DynamoDB
                                   |
                              CloudWatch
```

## AWS services

| Service | Role |
|---|---|
| Lambda + Function URL | Normalizes, validates and matches queries; exposes an HTTPS endpoint |
| DynamoDB | Stores categories, keywords and answer templates |
| IAM | Least-privilege role for Lambda (`dynamodb:Scan` only) |
| CloudWatch | Logs, metrics (Matched, Fallback, LatencyMs), Logs Insights |
| EC2 | Hosts the front-end web page with nginx |

## Folder structure

```
lambda/query_router.py          main Lambda function
data/seed_data.py               loads 25 categories into DynamoDB
web/index.html                  front-end page
ec2/user-data.sh                EC2 launch script (installs nginx + page)
iam/*.json                      IAM policies (replace ACCOUNT_ID)
tests/                          test event, PowerShell tests, Logs Insights queries
```

## Setup

1. **DynamoDB:** create table `QueryCategories`, partition key `category` (String), on-demand.
2. **Seed data:** create Lambda `seed-data`, paste `data/seed_data.py`, attach `iam/write-queries-policy.json`, run a test.
3. **Main function:** create Lambda `query-router` (Python), paste `lambda/query_router.py`,
   attach `iam/read-queries-policy.json`, set timeout to 10 seconds.
4. **Function URL:** Configuration -> Function URL -> auth type NONE, enable CORS
   (origin `*`, method `POST`, header `content-type`).
5. **EC2:** launch Amazon Linux 2023 (free tier), allow HTTP, paste `ec2/user-data.sh`
   into User data after replacing `YOUR_FUNCTION_URL` and `Your College Name`.

## Test

Use `tests/test_urls.ps1`. Expected: known question -> `matched: True`;
unknown question -> fallback message; empty query -> 400 error.

## Results (sample run)

9 matched, 1 fallback, average latency about 184 ms.

## Limitations

- No spelling correction or synonym understanding
- Full table scan on every request (fine for small tables)
- Function URL auth type NONE is public (demo only)
- Plain HTTP on EC2, no HTTPS

## Clean up after the demo

Terminate the EC2 instance and delete the Function URL.

> All fees, dates and contacts are demo data.
