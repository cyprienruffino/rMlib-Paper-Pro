#include "Device.h"

#include <unistdpp/file.h>

#include <algorithm>
#include <cstdlib>
#include <dirent.h>
#include <fcntl.h>
#include <unistd.h>

namespace rmlib::device {

namespace {
struct BaseDeviceName : BaseDevice {
  std::string_view name;
};

// Touch and pen come from AppLoad (qtfb), only the keys are read directly.
const std::array<BaseDeviceName, 2> base_devices = { {
  { { InputType::Power, {} }, "snvs-powerkey" },
  { { InputType::Keyboard, {} }, "rM_Keyboard" },
} };
} // namespace

ErrorOr<DeviceType>
getDeviceType() {
  static const auto result = []() -> ErrorOr<DeviceType> {
#ifdef EMULATE
    // A Paper Pro, or a Move with RMLIB_EMULATE=move
    const auto* emulated = getenv("RMLIB_EMULATE");
    return emulated != nullptr && std::string_view(emulated) == "move"
             ? DeviceType::paperProMove
             : DeviceType::paperPro;
#else
    constexpr auto path = "/sys/devices/soc0/machine";
    auto name = TRY(unistdpp::readFile(path));
    if (name.find("Ferrari") != std::string::npos) {
      return DeviceType::paperPro;
    }
    if (name.find("Chiappa") != std::string::npos) {
      return DeviceType::paperProMove;
    }
    return Error::make("Not a reMarkable Paper Pro or Paper Pro Move: " + name);
#endif
  }();

  return result;
}

Size
getScreenSize(DeviceType type) {
  switch (type) {
    case DeviceType::paperProMove:
      return { 954, 1696 };
    default:
    case DeviceType::paperPro:
      return { 1620, 2160 };
  }
}

std::optional<BaseDevice>
getBaseDevice(std::string_view name) {
  for (const auto& device : base_devices) {
    if (name.find(device.name) != std::string_view::npos) {
      return device;
    }
  }
  return std::nullopt;
}

std::vector<std::string>
listDirectory(std::string_view path, bool onlyFiles) {
  auto* dir = opendir(path.data());
  if (dir == nullptr) {
    return {};
  }

  std::vector<std::string> result;
  for (auto* dirent = readdir(dir); dirent != nullptr; dirent = readdir(dir)) {
    if (onlyFiles && (dirent->d_type != DT_REG && dirent->d_type != DT_LNK)) {
      continue;
    }
    result.push_back(std::string(path) + "/" + std::string(dirent->d_name));
  }

  closedir(dir);

  std::sort(result.begin(), result.end());
  return result;
}

std::optional<BatteryInfo>
getBatteryInfo() {
#ifdef EMULATE
  return BatteryInfo{ .percentage = 100, .isCharging = false };
#else
  // Not read on the Paper Pro family yet
  return std::nullopt;
#endif
}

std::optional<std::string>
getKeyboardLanguage(std::string_view devicePath) {
  const auto slash = devicePath.rfind('/');
  const auto name =
    devicePath.substr(slash == std::string_view::npos ? 0 : slash + 1);
  const auto path =
    "/sys/class/input/" + std::string(name) + "/device/device/language";
  auto language = unistdpp::readFile(path);
  if (!language) {
    return std::nullopt;
  }
  auto result = *language;
  while (!result.empty() && (result.back() == '\n' || result.back() == ' ')) {
    result.pop_back();
  }
  if (result.empty()) {
    return std::nullopt;
  }
  return result;
}

bool
isPogoConnected() {
#ifndef EMULATE
  constexpr auto path = "/sys/pogo/status/pogo_connected";
#else
  constexpr auto path = "/tmp/pogo";
#endif

  return unistdpp::open(path, O_RDONLY)
    .and_then([](unistdpp::FD fd) {
      return fd.readAll<char>().transform([&](char buf) { return buf == '1'; });
    })
    .value_or(false);
}
} // namespace rmlib::device
