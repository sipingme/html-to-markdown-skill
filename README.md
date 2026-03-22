# HTML to Markdown Skill

A ClawHub skill for converting HTML to Markdown using [@siping/html-to-markdown-node](https://www.npmjs.com/package/@siping/html-to-markdown-node).

## Features

- Convert HTML strings to Markdown
- Convert HTML files to Markdown files
- Fetch and convert HTML from URLs
- Support for relative URL resolution
- CSS selector support for extracting specific content
- Smart escaping mode

## Installation

### 1. Install the npm package

```bash
npm install -g @siping/html-to-markdown-node
```

### 2. Clone this skill repository

```bash
git clone https://github.com/sipingme/html-to-markdown-skill.git
cd html-to-markdown-skill
npm install
```

## Usage

### Convert HTML String

```bash
bash scripts/convert.sh convert --html '<strong>Bold Text</strong>'
```

Output:
```json
{
  "success": true,
  "markdown": "**Bold Text**",
  "length": 13
}
```

### Convert HTML File

```bash
bash scripts/convert.sh convert-file \
  --input input.html \
  --output output.md
```

### Convert URL

```bash
bash scripts/convert.sh convert-url \
  --url 'https://example.com/article'
```

### With CSS Selector

```bash
bash scripts/convert.sh convert-url \
  --url 'https://example.com/article' \
  --selector 'article.content'
```

## ClawHub Integration

This skill is designed to work with ClawHub. Once installed, AI agents can automatically use it when users request HTML to Markdown conversion.

See [SKILL.md](./SKILL.md) for detailed documentation on how AI agents should use this skill.

## Documentation

- [Quick Start Guide](./references/quick-start.md)
- [API Documentation](./references/api.md)
- [Skill Documentation](./SKILL.md)

## Configuration

The skill configuration is defined in [config.json](./config.json):

- **Commands**: `convert`, `convert-file`, `convert-url`
- **Dependencies**: `@siping/html-to-markdown-node@^1.0.1`
- **Node Version**: >=18.0.0

## License

MIT

## Author

Ping Si <sipingme@gmail.com>

## Repository

- Skill: https://github.com/sipingme/html-to-markdown-skill
- npm Package: https://www.npmjs.com/package/@siping/html-to-markdown-node
