---
name: chat-init
description: Set the chat channel this user uses for this project (stored locally in .yn/chat/config.yaml, not committed).
argument-hint: "<channel, e.g. chat12345>"
disable-model-invocation: true
allowed-tools: Bash(bash *scripts/chat/init.sh*)
---
Every project needs a chat channel, and each user chooses their own: the setting is personal and is not committed. The channel id is not a secret. The webhook is a secret and never goes into the project.

1. Take the channel from the argument. From a chat link, it is the value of `IM_DIALOG` (for example `chat12345`). If none was given, ask for it; do not guess and do not reuse the channel of another project.
2. Run `bash "${CLAUDE_SKILL_DIR}/../../scripts/chat/init.sh" <channel>`. It writes `.yn/chat/config.yaml` and adds `.yn/chat/` to `.git/info/exclude`.
3. Tell the user the setting is local to their checkout, that one session can use another channel with `/yn-core:chat-add --channel <channel> …`, and that they need their own webhook in `YN_CHAT_WEBHOOK` (or `BITRIX_WEBHOOK`), in the environment or in `~/private-env.env`. Never ask the user to paste the webhook into the conversation.
