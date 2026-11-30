MAIN  = window.goose # temporary main file
GOOSE = goose
SRC   = $(wildcard *.goose)
NAME  = run

CC     = cc
CFLAGS = -O2 -Wno-attributes
BUILD  = build/
WINCC  = /usr/bin/x86_64-w64-mingw32-gcc

all: $(NAME).exe

$(BUILD):
	mkdir -p $@

$(BUILD)$(NAME).c: $(SRC) | $(BUILD)
	$(GOOSE) -o $@ $(MAIN)

$(BUILD)goose_runtime.c: | $(BUILD)
	$(GOOSE) --emit-runtime $@

$(BUILD)goose_runtime.o: $(BUILD)goose_runtime.c
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)goose_runtime_win.o: $(BUILD)goose_runtime.c
	$(WINCC) $(CFLAGS) -c $< -o $@

$(NAME): $(BUILD)$(NAME).c $(BUILD)goose_runtime.o
	$(CC) $(CFLAGS) $^ -o $@ -lm -pthread

$(NAME).exe: $(BUILD)$(NAME).c $(BUILD)goose_runtime_win.o
	$(WINCC) $(CFLAGS) $^ -o $@ -lm -pthread

clean:
	rm -rf $(BUILD) $(NAME) $(NAME).exe

.PHONY: all clean
