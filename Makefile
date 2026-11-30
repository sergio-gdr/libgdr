ifeq ($(origin CC),default)
  CC = gcc
endif
CFLAGS +=
COMPILE_COMMAND := bear -a
SANITIZERS := -fsanitize=address -fsanitize=undefined

# support out-of-source build
MAKEFILE_DIR := $(dir $(MAKEFILE_LIST))

POOL_DIR := $(dir $(MAKEFILE_DIR))pool
ARENA_DIR := $(dir $(MAKEFILE_DIR))arena
OBJS := $(POOL_DIR)/pool.o $(ARENA_DIR)/arena.o
HEADERS := $(patsubst %.o,%.h,$(OBJS))
INCLUDE_DIR := $(MAKEFILE_DIR)include
INCLUDES := $(INCLUDE_DIR)/*.h

TESTS_DIR := $(dir $(MAKEFILE_DIR))tests
TESTS := $(patsubst %.c,%,$(wildcard $(TESTS_DIR)/*.c))

all: libgdr.so

libgdr.so: $(OBJS) $(HEADERS) $(INCLUDES)
	$(COMPILE_COMMAND) -- $(CC) $(SANITIZERS) -fPIC -shared -I$(INCLUDE_DIR) -g -std=c23 $(CFLAGS) -o $(@) $(OBJS)

%.o: %.c
	$(COMPILE_COMMAND) -- $(CC) $(SANITIZERS) -c -I$(INCLUDE_DIR) -g -std=c23 $(CFLAGS) -o $(@) $<

check: all run_tests

run_tests: tests
	@for test in $(TESTS); do \
		LD_LIBRARY_PATH=. "$$test"; \
	done
	@rm -rf $(TESTS)

tests: all $(TESTS)

$(TESTS_DIR)/arena: $(TESTS_DIR)/arena.c libgdr.so
	$(COMPILE_COMMAND) -- $(CC) $(SANITIZERS) -I$(ARENA_DIR) -g -std=c23 $(CFLAGS) -o $@ $< -L$(MAKEFILE_DIR) -lgdr

$(TESTS_DIR)/pool: $(TESTS_DIR)/pool.c libgdr.so
	$(COMPILE_COMMAND) -- $(CC) $(SANITIZERS) -I$(POOL_DIR) -g -std=c23 $(CFLAGS) -o $@ $< -L$(MAKEFILE_DIR) -lgdr

$(TESTS_DIR)/%: $(TESTS_DIR)/%.c
	$(COMPILE_COMMAND) -- $(CC) $(SANITIZERS) -I$(INCLUDE_DIR) -g -std=c23 $(CFLAGS) -o $@ $<

clean:
	@rm -rf $(TESTS) libgdr.so $(OBJS)

.PHONY: all check run_tests clean tests
.SUFFIXES:
