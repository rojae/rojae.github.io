#!/usr/bin/env bash
#
# Run jekyll serve with the local writing editor and print the admin page address

set -eu

cd "$(dirname "$0")/.."

host="127.0.0.1"
port="4000"

help() {
  echo "Usage:"
  echo
  echo "   bash tools/admin.sh [options]"
  echo
  echo "Options:"
  echo "     -P, --port [PORT]    Port to listen on. Default: 4000."
  echo "     -h, --help           Print this help information."
}

while (($#)); do
  opt="$1"
  case $opt in
  -P | --port)
    port="$2"
    shift 2
    ;;
  -h | --help)
    help
    exit 0
    ;;
  *)
    echo -e "> Unknown option: '$opt'\n"
    help
    exit 1
    ;;
  esac
done

export BUNDLE_GEMFILE="$PWD/tools/jekyll-admin/Gemfile"

bundle check >/dev/null || bundle install

echo -e "\n> Editor: http://$host:$port/admin\n"

# Watch mode races with the editor save, so the editor rebuilds the site itself instead.
exec bundle exec jekyll serve --no-watch --host "$host" --port "$port"
