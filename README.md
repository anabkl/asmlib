# asmlib

`asmlib` is a small, C-compatible static library written in x86_64 Assembly with NASM syntax. It re-implements a focused set of libc-style routines in a clean, educational style inspired by the 42 `libasm` project.

The goal is not to beat libc. The goal is to understand how ordinary C calls map onto registers, stack alignment, syscalls, errno, and ABI details.

## Platform note

This project targets **x86_64** assembly.

On macOS Apple Silicon (`arm64`), the source still builds as x86_64 Mach-O when NASM and an x86_64-capable toolchain are available, but running the test binary may require Rosetta. For the most natural experience, use an Intel Mac, an x86_64 Linux machine, or an x86_64 Linux VM/container.

Recent Apple linkers may warn that NASM Mach-O objects have no platform load command. That warning is metadata-related; the generated x86_64 binary still links and runs when the host supports it.

## Features

- NASM x86_64 source files, one function per file
- C-compatible static library: `libasmlib.a`
- macOS and Linux platform conditionals
- Correct System V AMD64 calling convention for C functions
- Direct syscall wrappers for `read` and `write`
- errno handling for syscall failures
- Colored C test suite comparing behavior with libc

## Implemented functions

Mandatory:

- `ft_strlen`
- `ft_strcpy`
- `ft_strcmp`
- `ft_strdup`
- `ft_write`
- `ft_read`

Extra:

- `ft_memset`
- `ft_memcpy`
- `ft_atoi`
- `ft_strchr`
- `ft_strrchr`
- `ft_strcat`

## Project architecture

```text
asmlib/
├── include/
│   ├── asmdefs.inc
│   └── asmlib.h
├── src/
│   ├── ft_atoi.s
│   ├── ft_memcpy.s
│   ├── ft_memset.s
│   ├── ft_read.s
│   ├── ft_strcat.s
│   ├── ft_strchr.s
│   ├── ft_strcmp.s
│   ├── ft_strcpy.s
│   ├── ft_strdup.s
│   ├── ft_strlen.s
│   ├── ft_strrchr.s
│   └── ft_write.s
├── tests/
│   └── main.c
├── Makefile
└── README.md
```

`include/asmdefs.inc` centralizes platform differences:

- Linux uses ELF64 symbols such as `ft_strlen`
- macOS uses Mach-O symbols such as `_ft_strlen`
- Linux syscall numbers differ from macOS syscall numbers
- Linux uses `__errno_location`
- macOS uses `__error`, exposed to assembly as `___error`

## Install NASM

macOS:

```sh
brew install nasm
```

Debian/Ubuntu:

```sh
sudo apt update
sudo apt install nasm build-essential
```

Fedora:

```sh
sudo dnf install nasm gcc make
```

Arch Linux:

```sh
sudo pacman -S nasm base-devel
```

## Build

```sh
make
```

This creates:

```text
libasmlib.a
```

Show detected build settings:

```sh
make info
```

## Run tests

```sh
make test
```

The test suite compares the assembly functions against libc and prints colored `PASS` / `FAIL` results.

## Clean

```sh
make clean
make fclean
make re
```

## Example usage

Create `example.c`:

```c
#include "include/asmlib.h"
#include <stdio.h>

int main(void)
{
    printf("%zu\n", ft_strlen("hello from asm"));
    return 0;
}
```

Build and link:

```sh
make
cc -Wall -Wextra -Werror -Iinclude example.c -L. -lasmlib -o example
./example
```

On macOS, if you are targeting x86_64 explicitly:

```sh
cc -arch x86_64 -Wall -Wextra -Werror -Iinclude example.c -L. -lasmlib -o example
```

## Function notes

| Function | Description |
| --- | --- |
| `ft_strlen` | Counts bytes until the first `NUL` terminator. |
| `ft_strcpy` | Copies a source C string into a destination buffer. |
| `ft_strcmp` | Compares two C strings byte by byte as unsigned characters. |
| `ft_strdup` | Allocates a new string with `malloc` and copies the source string. |
| `ft_write` | Invokes the platform write syscall and sets `errno` on failure. |
| `ft_read` | Invokes the platform read syscall and sets `errno` on failure. |
| `ft_memset` | Fills a memory range with a byte value. |
| `ft_memcpy` | Copies bytes from source to destination. Overlap is undefined, like libc `memcpy`. |
| `ft_atoi` | Converts a decimal string prefix to an `int`. |
| `ft_strchr` | Finds the first occurrence of a character in a C string. |
| `ft_strrchr` | Finds the last occurrence of a character in a C string. |
| `ft_strcat` | Appends a source C string to the end of a destination C string. |

## Portfolio angle

This project is intentionally small but professional: readable assembly, clear register comments, ABI-aware calls, platform-specific syscall behavior, and a real test harness. It is a strong portfolio piece because it demonstrates low-level fundamentals while still being easy for reviewers to build, inspect, and extend.
