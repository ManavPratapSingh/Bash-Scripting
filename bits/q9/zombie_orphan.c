#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
#include <signal.h>

// Signal handler for SIGCHLD
void handle_sigchld(int sig) {
    // waitpid() with WNOHANG will reap all terminated children
    // without blocking if there are no terminated children.
    while (waitpid(-1, NULL, WNOHANG) > 0);
    printf("[Parent] SIGCHLD received and handled. Zombie child reaped.\n");
}

int main() {
    pid_t pid1, pid2;

    printf("--- Demonstrating Zombie and Orphan Processes ---\n");

    // --- Zombie Process Handling ---
    printf("\n--- 1. Zombie Process Demonstration ---\n");

    // Set up the signal handler for SIGCHLD
    signal(SIGCHLD, handle_sigchld);

    pid1 = fork();

    if (pid1 < 0) {
        perror("fork failed");
        exit(1);
    } else if (pid1 == 0) {
        // First Child Process
        printf("[Child 1] PID: %d. I will terminate immediately to become a zombie.\n", getpid());
        exit(0); // Child terminates
    } else {
        // Parent Process
        printf("[Parent] Created Child 1 with PID: %d.\n", pid1);
        printf("[Parent] I will sleep for 2 seconds. Child 1 is now a zombie, but SIGCHLD will clean it up.\n");
        sleep(2); // Give time for the signal to be handled
        printf("[Parent] My work for the zombie demo is done.\n");
    }

    // --- Orphan Process Handling ---
    printf("\n--- 2. Orphan Process Demonstration ---\n");

    pid2 = fork();

    if (pid2 < 0) {
        perror("fork failed");
        exit(1);
    } else if (pid2 == 0) {
        // Second Child Process
        printf("[Child 2] PID: %d, Parent PID: %d. Parent will terminate soon.\n", getpid(), getppid());
        sleep(3); // Give parent time to exit
        printf("[Child 2] Parent has terminated. I am now an orphan.\n");
        printf("[Child 2] My new Parent PID is: %d (This should be init/systemd).\n", getppid());
        printf("[Child 2] I will now exit.\n");
        exit(0);
    } else {
        // Parent Process
        printf("[Parent] Created Child 2 with PID: %d.\n", pid2);
        printf("[Parent] I will terminate in 1 second, orphaning Child 2.\n");
        sleep(1);
        printf("[Parent] Exiting now.\n");
        // The parent exits without waiting for the second child.
    }

    return 0;
}
