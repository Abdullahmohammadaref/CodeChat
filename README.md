# Code Chat

A simple AWS app that fetches a GitHub repo and answers questions about its architecture and bugs using Amazon Nova Lite via Amazon Bedrock.

## Demo

<video src="https://github.com/Abdullahmohammadaref/CodeChat/raw/main/demo.mp4" controls="controls" style="max-width: 100%;"></video>

## Structure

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
