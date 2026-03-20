# nginx-log-analyser

Shell script to analyze NGINX access logs and output top-5 metrics.

Project URL: https://roadmap.sh/projects/nginx-log-analyser

## Usage

1. Clone the repository:

   git clone https://github.com/marya/nginx-log-analyser.git

2. Run the script:

   chmod +x analyze_nginx_log.sh
   ./analyze_nginx_log.sh /path/to/access.log

3. Or pipe from stdin:

   cat /path/to/access.log | ./analyze_nginx_log.sh

## Output

- Top 5 IP addresses with the most requests
- Top 5 requested paths
- Top 5 response status codes
- Top 5 user agents
