#ifndef ASMLIB_H
#define ASMLIB_H

#include <stddef.h>
#include <sys/types.h>

#ifdef __cplusplus
extern "C" {
#endif

size_t  ft_strlen(const char *s);
char    *ft_strcpy(char *dst, const char *src);
int     ft_strcmp(const char *s1, const char *s2);
char    *ft_strdup(const char *s);
ssize_t ft_write(int fd, const void *buf, size_t count);
ssize_t ft_read(int fd, void *buf, size_t count);

void    *ft_memset(void *s, int c, size_t n);
void    *ft_memcpy(void *dst, const void *src, size_t n);
int     ft_atoi(const char *nptr);
char    *ft_strchr(const char *s, int c);
char    *ft_strrchr(const char *s, int c);
char    *ft_strcat(char *dst, const char *src);

#ifdef __cplusplus
}
#endif

#endif
