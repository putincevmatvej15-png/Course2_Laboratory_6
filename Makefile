CXX = g++
CXXFLAGS = -std=c++17 -O2 -Wall -Wextra
LDFLAGS = -lpqxx -lpq

all: coffee_app

coffee_app: main.cpp
	$(CXX) $(CXXFLAGS) main.cpp -o coffee_app $(LDFLAGS)

go:
	go mod tidy
	go build -o coffee_app_go main.go

clean:
	rm -f coffee_app coffee_app_go
