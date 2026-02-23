# Add Proton Email & Calendar MCP Tools

Create MCP tools for NanoClaw to interact with Proton Mail (via Proton Bridge) for email and calendar operations.

## Prerequisites

Proton Bridge must be running on localhost:
- IMAP: `127.0.0.1:1143`
- SMTP: `127.0.0.1:1025`
- Credentials are in `.env` as `PROTON_BRIDGE_PASSWORD`

## Steps

### 1. Install Dependencies

```bash
npm install imap-simple nodemailer tsdav mailparser
npm install -D @types/imap-simple @types/nodemailer @types/mailparser
```

### 2. Create Email Tools

Create `tools/proton-email.js` with these MCP tools:

#### `read_emails`
- **Input**: `{ folder?: string, limit?: number, since?: string }`
- **Action**: Connect to IMAP on `127.0.0.1:1143`, fetch messages from the specified folder (default INBOX)
- **Output**: Array of `{ id, from, to, subject, date, body_preview }`
- Use `imap-simple` with TLS disabled (bridge handles encryption)

#### `send_email`
- **Input**: `{ to: string, subject: string, body: string, html?: boolean }`
- **Action**: Send via SMTP on `127.0.0.1:1025` using `nodemailer`
- **Output**: `{ message_id, status }`
- Configure transporter with `secure: false` (bridge handles encryption)

#### `search_emails`
- **Input**: `{ query: string, folder?: string, limit?: number }`
- **Action**: IMAP search with the query string
- **Output**: Array of matching messages

### 3. Create Calendar Tools

Create `tools/proton-calendar.js` with these MCP tools:

#### `list_events`
- **Input**: `{ start?: string, end?: string }`
- **Action**: Connect to Proton CalDAV via `tsdav`, list events in the date range
- **Output**: Array of `{ id, summary, start, end, location, description }`

#### `create_event`
- **Input**: `{ summary: string, start: string, end: string, location?: string, description?: string }`
- **Action**: Create a new CalDAV event
- **Output**: `{ id, status }`

### 4. Register Tools

Add the tools to the MCP tool registry in the NanoClaw configuration so they are available to the assistant.

### 5. Test

```bash
# Test email reading
claude -p "Read my last 3 emails"

# Test email sending
claude -p "Send a test email to myself with subject 'Test from n'"

# Test calendar
claude -p "What events do I have this week?"
```

## Connection Details

```javascript
// IMAP config
const imapConfig = {
  imap: {
    user: process.env.PROTON_EMAIL,
    password: process.env.PROTON_BRIDGE_PASSWORD,
    host: '127.0.0.1',
    port: 1143,
    tls: false,
    authTimeout: 10000,
  }
};

// SMTP config
const smtpConfig = {
  host: '127.0.0.1',
  port: 1025,
  secure: false,
  auth: {
    user: process.env.PROTON_EMAIL,
    pass: process.env.PROTON_BRIDGE_PASSWORD,
  }
};
```
