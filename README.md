# Server Performance Stats Script

## About This Project
This project provides a simple yet powerful shell script (`server-stats.sh`) to analyze basic server performance statistics on any Linux system. It helps system administrators and developers quickly debug issues and understand their server's resource utilization.

**Key Features:**
*   **Total CPU Usage**: Real-time CPU usage percentage.
*   **Total Memory Usage**: Free vs. Used memory stats with percentages.
*   **Total Disk Usage**: Free vs. Used disk stats for the entire system and root partition.
*   **Top 5 Processes**: Lists the top 5 processes consuming the most CPU and Memory.
*   **Extra Stats**: OS version, Uptime, Load Average, Logged-in users, and Failed login attempts.

## How to Setup

1.  **Clone the repository** or **download the script** to your local machine.
    ```bash
    git clone https://github.com/yourusername/server-performance-stats.git
    # Or simply download server-stats.sh
    ```
2.  **Ensure you have a Linux environment**. This script is designed for Linux systems (Ubuntu, Debian, CentOS, etc.). Windows users should use WSL.

## How to Run

### Option 1: Using WSL (Windows Subsystem for Linux)
If you are on Windows, the easiest way to run this is via WSL (e.g., Ubuntu on Windows).

1.  Open your WSL terminal.
2.  Navigate to the directory where you saved the script.
    *   Note: Windows drives are mounted under `/mnt/`.
    *   Example: `cd /mnt/c/Users/YourName/Desktop/Project`
3.  Make the script executable and run it:
    ```bash
    chmod +x server-stats.sh
    ./server-stats.sh
    ```

### Option 2: Remote Linux Server
To run this on a remote VPS or cloud instance:

1.  **Copy the script** to your server:
    ```bash
    scp server-stats.sh user@your-server-ip:/home/user/
    ```
2.  **SSH into your server**:
    ```bash
    ssh user@your-server-ip
    ```
3.  **Run the script**:
    ```bash
    cd /home/user/
    chmod +x server-stats.sh
    ./server-stats.sh
    ```
