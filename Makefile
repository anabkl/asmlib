NAME := libasmlib.a
TEST_BIN := tests/asmlib_tests

NASM ?= nasm
CC ?= cc
AR ?= ar
ARFLAGS := rcs

UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ASM_SRCS := $(sort $(wildcard src/*.s))
OBJS := $(ASM_SRCS:src/%.s=build/%.o)

CFLAGS := -Wall -Wextra -Werror -Iinclude
LDFLAGS :=

ifeq ($(UNAME_S),Darwin)
    PLATFORM := MACOS
    NASM_FORMAT := macho64
    CFLAGS += -arch x86_64
    LDFLAGS += -arch x86_64
else ifeq ($(UNAME_S),Linux)
    PLATFORM := LINUX
    NASM_FORMAT := elf64
else
    $(error Unsupported OS "$(UNAME_S)". This project supports macOS and Linux.)
endif

NASMFLAGS := -f $(NASM_FORMAT) -Iinclude/ -D$(PLATFORM)

.PHONY: all test clean fclean re info

all: $(NAME)

$(NAME): $(OBJS)
	$(AR) $(ARFLAGS) $@ $^

build/%.o: src/%.s include/asmdefs.inc | build
	$(NASM) $(NASMFLAGS) $< -o $@

build:
	mkdir -p build

test: $(NAME)
	$(CC) $(CFLAGS) tests/main.c -L. -lasmlib $(LDFLAGS) -o $(TEST_BIN)
	./$(TEST_BIN)

info:
	@echo "OS:          $(UNAME_S)"
	@echo "CPU:         $(UNAME_M)"
	@echo "Platform:    $(PLATFORM)"
	@echo "NASM format: $(NASM_FORMAT)"
	@echo "Target:      x86_64"
	@if [ "$(UNAME_S)" = "Darwin" ] && [ "$(UNAME_M)" = "arm64" ]; then \
		echo "Note: Apple Silicon detected. Build targets x86_64 and tests may require Rosetta."; \
	fi

clean:
	rm -rf build $(TEST_BIN) tests/*.dSYM

fclean: clean
	rm -f $(NAME)

re: fclean all
