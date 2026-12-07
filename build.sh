#!/bin/sh
# Builds the hostable copy of the app into ./site
# Cloudflare Pages runs this:  Build command = sh build.sh   Output directory = site
set -e
rm -rf site
mkdir site
{
  printf '<!doctype html>\n<html lang="en">\n<head>\n<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">\n</head>\n<body>\n'
  cat index.html
  printf '\n</body>\n</html>\n'
} > site/index.html
cp words.js plurals.js verbs.js saetze.js topics.js art.js weave.js app.js site/
echo "Built site/"
