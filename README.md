# Code Chat

A simple AWS app that fetches a GitHub repo and answers questions about its architecture and bugs using Amazon Nova Lite via Amazon Bedrock.

## Demo

![Demo](./demo.gif)

## Architecture & Structure

```mermaid
flowchart TD
    S3["<b>Amazon S3</b><br/>Static HTML interface"]
    B["<b>Browser</b><br/>Repository URL + task prompt"]
    L["<b>AWS Lambda</b><br/>Request handler · scoped IAM role"]
    BR["<b>Amazon Bedrock</b><br/>Nova Lite inference"]
    R["<b>Browser Response</b><br/>Rendered analysis result"]
    CW["CloudWatch logs · budget alert monitors cost"]

    S3 --> B
    B --> L
    L -->|invoke| BR
    BR --> R
    R ~~~ CW

    style L stroke-width:2.5px
```


- `backend/` - Lambda function (`lambda_function.py`, Python 3.13 + Bedrock `converse` API), `iam-policy.json`, and `test-event.json`.
- `frontend/` - Single-page UI (`app.html`).
- `scripts/` - `deploy.sh` and `cleanup.sh` for deploying and removing AWS resources.

## Setup

1. Deploy the backend:
   ```bash
   ./scripts/deploy.sh
   ```
2. Open `frontend/app.html` and fill in `API_URL` with your deployed endpoint URL.
3. Open `frontend/app.html` in your browser.

## Cleanup

Delete the AWS resources when you are done:

```bash
./scripts/cleanup.sh
```

## Credits

Based on [build-your-first-ai-app-on-aws](https://github.com/WahidSaeed/build-your-first-ai-app-on-aws) by [WahidSaeed](https://github.com/WahidSaeed).

- `scripts/` are by WahidSaeed.
- `backend/` and `frontend/` are heavily modified by me from the original workshop files.
