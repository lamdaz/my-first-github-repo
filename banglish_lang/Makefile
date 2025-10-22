CC = gcc
FLEX = flex
BISON = bison
CFLAGS = -Wall -Wextra -std=c11
LDFLAGS = -lfl

PARSER = banglish

all: $(PARSER)

$(PARSER): banglish.tab.c lex.yy.c main.o
	$(CC) $(CFLAGS) -o $@ banglish.tab.c lex.yy.c main.o $(LDFLAGS)

banglish.tab.c banglish.tab.h: banglish.y
	$(BISON) -d -v $<

lex.yy.c: banglish.l banglish.tab.h
	$(FLEX) -o $@ $<

main.o: main.c banglish.tab.h
	$(CC) $(CFLAGS) -c main.c

clean:
	rm -f banglish.tab.c banglish.tab.h banglish.output lex.yy.c main.o $(PARSER)

.PHONY: all clean
