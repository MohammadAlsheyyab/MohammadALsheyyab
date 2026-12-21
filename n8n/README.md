# n8n Workflow

This folder contains an n8n workflow that:

- Polls a Discord channel every minute.
- Reads new messages and stores processed message IDs.
- Uses Google Gemini to analyze text and images.
- Sends AI-generated replies back to Discord.

## Import

In n8n, select **Import from File** and choose `workflows/discord-ai-assistant.json`.

## Required setup

Set these values in n8n before activating the workflow:

- `DISCORD_BOT_TOKEN`: Discord bot token, exposed as `Bot {{$env.DISCORD_BOT_TOKEN}}` in HTTP header nodes.
- Discord channel ID: replace the channel ID in the Discord API URLs if needed.
- Google Gemini credentials: configure the Gemini credential named in the workflow.
- Data Table: create or map the required n8n Data Table used by the workflow.

Keep credentials in n8n credential fields or environment variables. Do not commit API keys or bot tokens.
