"""Main Lambda function: cleans a query, matches keywords in DynamoDB,
returns a predefined answer, and logs metrics to CloudWatch."""
import json, re, time, base64, boto3

table = boto3.resource("dynamodb").Table("QueryCategories")
FALLBACK = "Sorry, I don't have that answer yet. Please contact the admission office."


def normalize(text):
    """Lowercase, remove punctuation, collapse extra spaces."""
    return " ".join(re.sub(r"[^\w\s]", " ", text.lower()).split())


def reply(code, body):
    return {"statusCode": code,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps(body)}


def lambda_handler(event, context):
    start = time.time()

    # 1. Read the request body
    try:
        raw = event.get("body") or "{}"
        if event.get("isBase64Encoded"):
            raw = base64.b64decode(raw).decode()
        query = json.loads(raw).get("query")
    except (ValueError, AttributeError):
        return reply(400, {"error": "Body must be a JSON object"})

    # 2. Validate
    if not isinstance(query, str) or len(query) > 500 or not normalize(query):
        return reply(400, {"error": "'query' must be 1-500 characters of text"})

    # 3. Keyword matching: the category with the highest score wins
    clean = f" {normalize(query)} "
    best, best_score = None, 0
    for item in table.scan()["Items"]:
        score = sum(len(k.split()) for k in item["keywords"]
                    if f" {normalize(k)} " in clean)
        if score > best_score:
            best, best_score = item, score

    # 4. Log metrics in CloudWatch Embedded Metric Format
    log = {
        "_aws": {"Timestamp": int(time.time() * 1000), "CloudWatchMetrics": [{
            "Namespace": "QueryRouter", "Dimensions": [[]],
            "Metrics": [{"Name": "Matched", "Unit": "Count"},
                        {"Name": "Fallback", "Unit": "Count"},
                        {"Name": "LatencyMs", "Unit": "Milliseconds"}]}]},
        "Matched": 1 if best else 0,
        "Fallback": 0 if best else 1,
        "LatencyMs": round((time.time() - start) * 1000, 2),
        "category": best["category"] if best else None,
    }
    if not best:  # mask emails and long numbers before logging
        log["unmatchedQuery"] = re.sub(r"\S+@\S+|\d{4,}", "***", query)
    print(json.dumps(log))

    # 5. Return the answer or the fallback
    return reply(200, {"matched": bool(best),
                       "category": log["category"],
                       "answer": best["answer"] if best else FALLBACK})
