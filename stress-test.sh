for i in {1..10000000}; do
  curl -s -o /dev/null http://localhost:8080 &
done