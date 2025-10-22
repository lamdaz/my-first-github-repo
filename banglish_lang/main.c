#include <stdio.h>
#include <stdlib.h>

extern FILE *yyin;
int yyparse(void);

static void print_banner(void) {
    printf("Banglish Interactive Shell\n");
    printf("Lekho Python moto program Banglish-e! (Press Ctrl+D to exit)\n");
}

int main(int argc, char **argv) {
    if (argc > 2) {
        fprintf(stderr, "Usage: %s [script.bgl]\n", argv[0]);
        return EXIT_FAILURE;
    }

    if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            perror("Could not open source file");
            return EXIT_FAILURE;
        }
    } else {
        print_banner();
    }

    int parse_status = yyparse();

    if (argc == 2 && yyin) {
        fclose(yyin);
    }

    return parse_status == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
