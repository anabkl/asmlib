#define _POSIX_C_SOURCE 200809L

#include "asmlib.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define GREEN "\033[32m"
#define RED   "\033[31m"
#define CYAN  "\033[36m"
#define RESET "\033[0m"

static int g_total;
static int g_failed;

static void expect(const char *name, int ok)
{
    ++g_total;
    if (ok) {
        printf(GREEN "PASS" RESET " %s\n", name);
    } else {
        ++g_failed;
        printf(RED "FAIL" RESET " %s\n", name);
    }
}

static int same_sign(int a, int b)
{
    return (a == 0 && b == 0) || (a < 0 && b < 0) || (a > 0 && b > 0);
}

static int same_location(const char *base, const char *expected, const char *actual)
{
    if (expected == NULL || actual == NULL)
        return expected == actual;
    return (expected - base) == (actual - base);
}

static void test_strings(void)
{
    char dst_libc[64];
    char dst_asm[64];
    char cat_libc[64] = "hello";
    char cat_asm[64] = "hello";
    const char original[] = "duplicated text";
    const char *samples[] = {"", "assembly", "hello world", "line\nbreak", NULL};
    const char *cmp_a[] = {"", "abc", "abc", "abcd", "xyz", "same", NULL};
    const char *cmp_b[] = {"", "abc", "abd", "abc", "abc", "same", NULL};

    for (size_t i = 0; samples[i] != NULL; ++i)
        expect("ft_strlen matches strlen", ft_strlen(samples[i]) == strlen(samples[i]));

    expect("ft_strcpy returns dst",
        ft_strcpy(dst_asm, "copy me") == dst_asm);
    strcpy(dst_libc, "copy me");
    expect("ft_strcpy copies bytes",
        strcmp(dst_libc, dst_asm) == 0);

    for (size_t i = 0; cmp_a[i] != NULL; ++i)
        expect("ft_strcmp sign matches strcmp",
            same_sign(ft_strcmp(cmp_a[i], cmp_b[i]), strcmp(cmp_a[i], cmp_b[i])));

    expect("ft_strcat returns dst",
        ft_strcat(cat_asm, ", asm") == cat_asm);
    strcat(cat_libc, ", asm");
    expect("ft_strcat appends string",
        strcmp(cat_libc, cat_asm) == 0);

    char *dup = ft_strdup(original);
    expect("ft_strdup allocates and copies",
        dup != NULL && strcmp(dup, original) == 0);
    expect("ft_strdup returns distinct storage",
        dup != NULL && dup != original);
    free(dup);
}

static void test_search(void)
{
    const char *s = "banana";
    const char *with_empty = "";

    expect("ft_strchr finds first match",
        same_location(s, strchr(s, 'a'), ft_strchr(s, 'a')));
    expect("ft_strchr returns NULL when missing",
        same_location(s, strchr(s, 'z'), ft_strchr(s, 'z')));
    expect("ft_strchr can find terminator",
        same_location(s, strchr(s, '\0'), ft_strchr(s, '\0')));

    expect("ft_strrchr finds last match",
        same_location(s, strrchr(s, 'a'), ft_strrchr(s, 'a')));
    expect("ft_strrchr returns NULL when missing",
        same_location(s, strrchr(s, 'z'), ft_strrchr(s, 'z')));
    expect("ft_strrchr handles empty string terminator",
        same_location(with_empty, strrchr(with_empty, '\0'), ft_strrchr(with_empty, '\0')));
}

static void test_memory(void)
{
    unsigned char src[] = {0, 1, 2, 3, 4, 5, 250, 255};
    unsigned char libc_buf[16];
    unsigned char asm_buf[16];

    memset(libc_buf, 0xaa, sizeof(libc_buf));
    memset(asm_buf, 0xaa, sizeof(asm_buf));
    expect("ft_memset returns dst",
        ft_memset(asm_buf, 0x11, 8) == asm_buf);
    memset(libc_buf, 0x11, 8);
    expect("ft_memset matches memset",
        memcmp(libc_buf, asm_buf, sizeof(libc_buf)) == 0);

    memset(libc_buf, 0, sizeof(libc_buf));
    memset(asm_buf, 0, sizeof(asm_buf));
    expect("ft_memcpy returns dst",
        ft_memcpy(asm_buf, src, sizeof(src)) == asm_buf);
    memcpy(libc_buf, src, sizeof(src));
    expect("ft_memcpy matches memcpy",
        memcmp(libc_buf, asm_buf, sizeof(libc_buf)) == 0);
}

static void test_atoi(void)
{
    const char *cases[] = {
        "0", "42", "-42", "   +123abc", "\t\n\r\v\f -987", "+",
        "--1", "2147483647", "-2147483648", NULL
    };

    for (size_t i = 0; cases[i] != NULL; ++i)
        expect("ft_atoi matches atoi", ft_atoi(cases[i]) == atoi(cases[i]));
}

static void test_io(void)
{
    int fds[2];
    char buf[64];
    const char *msg = "pipe message";
    int pipe_ok;

    pipe_ok = pipe(fds) == 0;
    expect("pipe for ft_write test", pipe_ok);
    if (pipe_ok) {
        ssize_t written = ft_write(fds[1], msg, strlen(msg));
        ssize_t got = read(fds[0], buf, sizeof(buf));
        expect("ft_write writes to fd",
            written == (ssize_t)strlen(msg) && got == written &&
            memcmp(buf, msg, (size_t)got) == 0);
        close(fds[0]);
        close(fds[1]);
    }

    pipe_ok = pipe(fds) == 0;
    expect("pipe for ft_read test", pipe_ok);
    if (pipe_ok) {
        ssize_t sent = write(fds[1], msg, strlen(msg));
        ssize_t got = ft_read(fds[0], buf, sizeof(buf));
        expect("ft_read reads from fd",
            sent == (ssize_t)strlen(msg) && got == sent &&
            memcmp(buf, msg, (size_t)got) == 0);
        close(fds[0]);
        close(fds[1]);
    }

    errno = 0;
    expect("ft_write returns -1 and sets errno",
        ft_write(-1, msg, strlen(msg)) == -1 && errno == EBADF);

    errno = 0;
    expect("ft_read returns -1 and sets errno",
        ft_read(-1, buf, sizeof(buf)) == -1 && errno == EBADF);
}

int main(void)
{
    printf(CYAN "asmlib test suite\n" RESET);
    test_strings();
    test_search();
    test_memory();
    test_atoi();
    test_io();

    printf("\n%d/%d tests passed\n", g_total - g_failed, g_total);
    return g_failed == 0 ? 0 : 1;
}
