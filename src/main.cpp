#include <carla/client/Client.h>
#include <carla/client/Map.h>
#include <carla/client/World.h>

#include <chrono>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <string>

namespace cc = carla::client;
using namespace std::chrono_literals;

struct Settings {
  std::string host = "127.0.0.1";
  uint16_t port = 2000;
  uint32_t timeout_seconds = 10;
};

Settings ParseArguments(int argc, const char *argv[]) {
  Settings settings;

  if (argc >= 2) {
    settings.host = argv[1];
  }

  if (argc >= 3) {
    const auto port = std::stoi(argv[2]);
    if (port <= 0 || port > 65535) {
      throw std::runtime_error("Invalid CARLA port: " + std::to_string(port));
    }
    settings.port = static_cast<uint16_t>(port);
  }

  if (argc >= 4) {
    const auto timeout = std::stoi(argv[3]);
    if (timeout <= 0) {
      throw std::runtime_error("Timeout must be greater than zero.");
    }
    settings.timeout_seconds = static_cast<uint32_t>(timeout);
  }

  return settings;
}

int main(int argc, const char *argv[]) {
  try {
    const auto settings = ParseArguments(argc, argv);

    std::cout << "Connecting to CARLA server at " << settings.host << ":" << settings.port
              << " with timeout " << settings.timeout_seconds << "s" << std::endl;

    auto client = cc::Client(settings.host, settings.port);
    client.SetTimeout(std::chrono::seconds(settings.timeout_seconds));

    auto world = client.GetWorld();
    auto map = world.GetMap();

    std::cout << "Connected successfully." << std::endl;
    std::cout << "Current map: " << map->GetName() << std::endl;

    const auto available_maps = client.GetAvailableMaps();
    std::cout << "Available maps: " << available_maps.size() << std::endl;

    for (const auto &map_name : available_maps) {
      std::cout << "  - " << map_name << std::endl;
    }

    return 0;
  } catch (const std::exception &exception) {
    std::cerr << "CARLA C++ client failed: " << exception.what() << std::endl;
    std::cerr << "Usage: ./bin/cpp_client [host] [port] [timeout_seconds]" << std::endl;
    return 1;
  }
}
