#!/bin/bash
set -e

# Xóa server.pid cũ nếu có, tránh lỗi khi container restart
rm -f /myapp/tmp/pids/server.pid

exec "$@"