CXX = g++
CXXFLAGS = -std=c++17 -O2 -Wall -Wextra
RM = rm

SRC = xdftool.cpp
OBJ = $(SRC:.cpp=.o)

all: xdftool

xdftool: $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^ $(LDFLAGS)

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c -o $@ $<

clean:
	-$(RM) -f $(OBJ)

.PHONY: all clean
