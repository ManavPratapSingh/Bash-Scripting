#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <signal.h>
#include <sys/wait.h>

// Global flag to control the printing loop
volatile int color_state = 0; // 0: red, 1: yellow, 2: green

// Signal handler for SIGUSR1
void handle_sigusr1(int sig) {
    color_state = 1; // Change state to print yellow
}

// Signal handler for SIGUSR2
void handle_sigusr2(int sig) {
    color_state = 2; // Change state to print green
}

// Signal handler for SIGINT (Ctrl+C)
void handle_sigint(int sig) {
    printf("\n[Parent] Ctrl+C pressed. Parent PID: %d\n", getpid());
    // You might want to clean up and exit gracefully here
    exit(0);
}

int main() {
    pid_t child1, child2;

    // Set up signal handlers for the parent process
    signal(SIGUSR1, handle_sigusr1);
    signal(SIGUSR2, handle_sigusr2);
    signal(SIGINT, handle_sigint);

    // Create the first child process
    child1 = fork();
    if (child1 < 0) {
        perror("fork child1 failed");
        exit(1);
    }

    if (child1 == 0) {
        // First Child Process
        printf("[Child 1] PID: %d. Waiting for 5 seconds...\n", getpid());
        sleep(5);
        printf("[Child 1] Sending SIGUSR1 to parent (PID: %d).\n", getppid());
        kill(getppid(), SIGUSR1);
        exit(0);
    }

    // Create the second child process
    child2 = fork();
    if (child2 < 0) {
        perror("fork child2 failed");
        // It's good practice to kill the first child if the second fork fails
        kill(child1, SIGKILL);
        exit(1);
    }

    if (child2 == 0) {
        // Second Child Process
        printf("[Child 2] PID: %d. Waiting for 10 seconds...\n", getpid());
        sleep(10);
        printf("[Child 2] Sending SIGUSR2 to parent (PID: %d).\n", getppid());
        kill(getppid(), SIGUSR2);
        exit(0);
    }

    // Parent Process
    printf("[Parent] Created Child 1 with PID: %d\n", child1);
    printf("[Parent] Created Child 2 with PID: %d\n", child2);

    while (color_state != 2) {
        if (color_state == 0) {
            printf("red\n");
        } else if (color_state == 1) {
            printf("yellow\n");
        }
        sleep(1); // Print every second
    }

    printf("green\n");
    printf("[Parent] Received SIGUSR2. Stopping.\n");

    // Wait for both children to terminate to prevent zombies
    waitpid(child1, NULL, 0);
    waitpid(child2, NULL, 0);

    printf("[Parent] All children have terminated. Exiting.\n");

    return 0;
}
