#!/bin/bash

set -e

COMMAND=$1
shift

case "$COMMAND" in
  convert)
    HTML=""
    DOMAIN=""
    ESCAPE_MODE="smart"
    
    while [[ $# -gt 0 ]]; do
      case $1 in
        --html)
          HTML="$2"
          shift 2
          ;;
        --domain)
          DOMAIN="$2"
          shift 2
          ;;
        --escape-mode)
          ESCAPE_MODE="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1"
          exit 1
          ;;
      esac
    done
    
    if [ -z "$HTML" ]; then
      echo '{"success":false,"error":"HTML content is required"}'
      exit 1
    fi
    
    node -e "
      const { convertString } = require('@siping/html-to-markdown-node');
      const options = {};
      if ('$DOMAIN') options.domain = '$DOMAIN';
      if ('$ESCAPE_MODE') options.escapeMode = '$ESCAPE_MODE';
      try {
        const markdown = convertString(\`$HTML\`, options);
        console.log(JSON.stringify({
          success: true,
          markdown: markdown,
          length: markdown.length
        }, null, 2));
      } catch (error) {
        console.log(JSON.stringify({
          success: false,
          error: error.message
        }, null, 2));
        process.exit(1);
      }
    "
    ;;
    
  convert-file)
    INPUT_FILE=""
    OUTPUT_FILE=""
    DOMAIN=""
    
    while [[ $# -gt 0 ]]; do
      case $1 in
        --input)
          INPUT_FILE="$2"
          shift 2
          ;;
        --output)
          OUTPUT_FILE="$2"
          shift 2
          ;;
        --domain)
          DOMAIN="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1"
          exit 1
          ;;
      esac
    done
    
    if [ -z "$INPUT_FILE" ]; then
      echo '{"success":false,"error":"Input file is required"}'
      exit 1
    fi
    
    if [ ! -f "$INPUT_FILE" ]; then
      echo "{\"success\":false,\"error\":\"File not found: $INPUT_FILE\"}"
      exit 1
    fi
    
    node -e "
      const { convertString } = require('@siping/html-to-markdown-node');
      const fs = require('fs');
      const path = require('path');
      
      try {
        const html = fs.readFileSync('$INPUT_FILE', 'utf8');
        const options = {};
        if ('$DOMAIN') options.domain = '$DOMAIN';
        
        const markdown = convertString(html, options);
        
        if ('$OUTPUT_FILE') {
          const outputDir = path.dirname('$OUTPUT_FILE');
          if (!fs.existsSync(outputDir)) {
            fs.mkdirSync(outputDir, { recursive: true });
          }
          fs.writeFileSync('$OUTPUT_FILE', markdown, 'utf8');
          console.log(JSON.stringify({
            success: true,
            message: 'Converted successfully: $OUTPUT_FILE',
            inputFile: '$INPUT_FILE',
            outputFile: '$OUTPUT_FILE',
            length: markdown.length
          }, null, 2));
        } else {
          console.log(JSON.stringify({
            success: true,
            markdown: markdown,
            inputFile: '$INPUT_FILE',
            length: markdown.length
          }, null, 2));
        }
      } catch (error) {
        console.log(JSON.stringify({
          success: false,
          error: error.message
        }, null, 2));
        process.exit(1);
      }
    "
    ;;
    
  convert-url)
    URL=""
    SELECTOR=""
    
    while [[ $# -gt 0 ]]; do
      case $1 in
        --url)
          URL="$2"
          shift 2
          ;;
        --selector)
          SELECTOR="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1"
          exit 1
          ;;
      esac
    done
    
    if [ -z "$URL" ]; then
      echo '{"success":false,"error":"URL is required"}'
      exit 1
    fi
    
    node -e "
      const { convertString } = require('@siping/html-to-markdown-node');
      const https = require('https');
      const http = require('http');
      
      function fetchUrl(url) {
        return new Promise((resolve, reject) => {
          const client = url.startsWith('https') ? https : http;
          client.get(url, (res) => {
            if (res.statusCode !== 200) {
              reject(new Error(\`Failed to fetch URL: \${res.statusCode}\`));
              return;
            }
            let data = '';
            res.on('data', chunk => data += chunk);
            res.on('end', () => resolve(data));
          }).on('error', reject);
        });
      }
      
      (async () => {
        try {
          const html = await fetchUrl('$URL');
          let contentToConvert = html;
          
          if ('$SELECTOR') {
            const { JSDOM } = require('jsdom');
            const dom = new JSDOM(html);
            const element = dom.window.document.querySelector('$SELECTOR');
            if (element) {
              contentToConvert = element.outerHTML;
            } else {
              console.log(JSON.stringify({
                success: false,
                error: 'Selector not found: $SELECTOR'
              }, null, 2));
              process.exit(1);
            }
          }
          
          const markdown = convertString(contentToConvert, { domain: '$URL' });
          console.log(JSON.stringify({
            success: true,
            markdown: markdown,
            url: '$URL',
            length: markdown.length
          }, null, 2));
        } catch (error) {
          console.log(JSON.stringify({
            success: false,
            error: error.message
          }, null, 2));
          process.exit(1);
        }
      })();
    "
    ;;
    
  *)
    echo "Unknown command: $COMMAND"
    echo "Available commands: convert, convert-file, convert-url"
    exit 1
    ;;
esac
