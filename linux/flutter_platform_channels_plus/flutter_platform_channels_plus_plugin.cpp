#include "flutter_platform_channels_plus_plugin.h"

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_linux.h>
#include <flutter/standard_method_codec.h>
#include <flutter/event_channel.h>
#include <flutter/event_stream_handler.h>
#include <flutter/basic_message_channel.h>
#include <sys/utsname.h>
#include <unistd.h>
#include <memory>
#include <sstream>
#include <map>
#include <thread>
#include <chrono>
#include <ctime>

namespace {

class FlutterPlatformChannelsPlusPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarLinux *registrar);

  FlutterPlatformChannelsPlusPlugin();

  virtual ~FlutterPlatformChannelsPlusPlugin();

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> method_channel_;
  std::unique_ptr<flutter::EventChannel<flutter::EncodableValue>> event_channel_;
  std::unique_ptr<flutter::BasicMessageChannel<flutter::EncodableValue>> message_channel_;
  std::map<std::string, std::unique_ptr<std::thread>> event_threads_;
};

// static
void FlutterPlatformChannelsPlusPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarLinux *registrar) {
  auto plugin = std::make_unique<FlutterPlatformChannelsPlusPlugin>();

  // Method channel
  auto method_channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      registrar->messenger(), "flutter_platform_channels_plus/methods",
      &flutter::StandardMethodCodec::GetInstance());
  method_channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });
  plugin->method_channel_ = std::move(method_channel);

  // Event channel
  auto event_channel = std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
      registrar->messenger(), "flutter_platform_channels_plus/events",
      &flutter::StandardMethodCodec::GetInstance());
  
  auto event_handler = std::make_unique<flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
      [plugin_pointer = plugin.get()](const flutter::EncodableValue* arguments,
                                      std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&& events)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        std::string channel_name = "default";
        if (arguments && std::holds_alternative<flutter::EncodableMap>(*arguments)) {
          const auto& map = std::get<flutter::EncodableMap>(*arguments);
          auto it = map.find(flutter::EncodableValue("channel"));
          if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
            channel_name = std::get<std::string>(it->second);
          }
        }
        
        // Start event thread
        auto thread = std::make_unique<std::thread>([channel_name, events = std::move(events)]() {
          while (true) {
            std::this_thread::sleep_for(std::chrono::seconds(2));
            
            flutter::EncodableMap event_data;
            event_data[flutter::EncodableValue("type")] = flutter::EncodableValue("linux_event");
            event_data[flutter::EncodableValue("timestamp")] = flutter::EncodableValue(
                std::to_string(std::chrono::duration_cast<std::chrono::milliseconds>(
                    std::chrono::system_clock::now().time_since_epoch()).count()));
            
            flutter::EncodableMap data;
            data[flutter::EncodableValue("platform")] = flutter::EncodableValue("Linux");
            data[flutter::EncodableValue("channel")] = flutter::EncodableValue(channel_name);
            
            struct utsname uname_info;
            if (uname(&uname_info) == 0) {
              data[flutter::EncodableValue("sysname")] = flutter::EncodableValue(uname_info.sysname);
              data[flutter::EncodableValue("release")] = flutter::EncodableValue(uname_info.release);
              data[flutter::EncodableValue("machine")] = flutter::EncodableValue(uname_info.machine);
            }
            
            event_data[flutter::EncodableValue("data")] = flutter::EncodableValue(data);
            
            events->Success(flutter::EncodableValue(event_data));
          }
        });
        
        plugin_pointer->event_threads_[channel_name] = std::move(thread);
        return nullptr;
      },
      [plugin_pointer = plugin.get()](const flutter::EncodableValue* arguments)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        std::string channel_name = "default";
        if (arguments && std::holds_alternative<flutter::EncodableMap>(*arguments)) {
          const auto& map = std::get<flutter::EncodableMap>(*arguments);
          auto it = map.find(flutter::EncodableValue("channel"));
          if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
            channel_name = std::get<std::string>(it->second);
          }
        }
        plugin_pointer->event_threads_.erase(channel_name);
        return nullptr;
      });
  
  event_channel->SetStreamHandler(std::move(event_handler));
  plugin->event_channel_ = std::move(event_channel);

  // Message channel
  auto message_channel = std::make_unique<flutter::BasicMessageChannel<flutter::EncodableValue>>(
      registrar->messenger(), "flutter_platform_channels_plus/messages",
      &flutter::StandardMethodCodec::GetInstance());
  message_channel->SetMessageHandler(
      [](const flutter::EncodableValue& message,
         const flutter::MessageReply<flutter::EncodableValue>& reply) {
        std::string channel_name = "default";
        flutter::EncodableValue actual_message = message;
        
        if (std::holds_alternative<flutter::EncodableMap>(message)) {
          const auto& map = std::get<flutter::EncodableMap>(message);
          auto it_channel = map.find(flutter::EncodableValue("channel"));
          auto it_message = map.find(flutter::EncodableValue("message"));
          
          if (it_channel != map.end() && std::holds_alternative<std::string>(it_channel->second)) {
            channel_name = std::get<std::string>(it_channel->second);
          }
          if (it_message != map.end()) {
            actual_message = it_message->second;
          }
        }
        
        std::string response = "Message received on Linux";
        if (std::holds_alternative<std::string>(actual_message)) {
          std::string msg = std::get<std::string>(actual_message);
          if (msg.find("hello") != std::string::npos) {
            response = "Hello from Linux C++!";
          } else if (msg.find("ping") != std::string::npos) {
            response = "linux_pong";
          }
        }
        
        flutter::EncodableMap reply_map;
        reply_map[flutter::EncodableValue("channel")] = flutter::EncodableValue(channel_name);
        reply_map[flutter::EncodableValue("message")] = flutter::EncodableValue(response);
        reply(flutter::EncodableValue(reply_map));
      });
  plugin->message_channel_ = std::move(message_channel);

  registrar->AddPlugin(std::move(plugin));
}

FlutterPlatformChannelsPlusPlugin::FlutterPlatformChannelsPlusPlugin() {}

FlutterPlatformChannelsPlusPlugin::~FlutterPlatformChannelsPlusPlugin() {
  for (auto& [channel, thread] : event_threads_) {
    if (thread && thread->joinable()) {
      thread->detach();
    }
  }
  event_threads_.clear();
}

void FlutterPlatformChannelsPlusPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  
  std::string method = method_call.method_name();
  std::string channel_name = "unknown";
  flutter::EncodableValue arguments;
  
  // Handle payload structure: {method, channel, arguments}
  if (method_call.arguments() && std::holds_alternative<flutter::EncodableMap>(*method_call.arguments())) {
    const auto& map = std::get<flutter::EncodableMap>(*method_call.arguments());
    auto it_method = map.find(flutter::EncodableValue("method"));
    auto it_channel = map.find(flutter::EncodableValue("channel"));
    auto it_args = map.find(flutter::EncodableValue("arguments"));
    
    if (it_method != map.end() && std::holds_alternative<std::string>(it_method->second)) {
      method = std::get<std::string>(it_method->second);
    }
    if (it_channel != map.end() && std::holds_alternative<std::string>(it_channel->second)) {
      channel_name = std::get<std::string>(it_channel->second);
    }
    if (it_args != map.end()) {
      arguments = it_args->second;
    }
  }

  if (method == "invoke") {
    // Extract nested method
    if (method_call.arguments() && std::holds_alternative<flutter::EncodableMap>(*method_call.arguments())) {
      const auto& map = std::get<flutter::EncodableMap>(*method_call.arguments());
      auto it = map.find(flutter::EncodableValue("method"));
      if (it != map.end() && std::holds_alternative<std::string>(it->second)) {
        method = std::get<std::string>(it->second);
      }
    }
  }

  if (method == "getPlatformInfo") {
    flutter::EncodableMap platform_info;
    platform_info[flutter::EncodableValue("platform")] = flutter::EncodableValue("Linux");
    
    struct utsname uname_info;
    if (uname(&uname_info) == 0) {
      platform_info[flutter::EncodableValue("version")] = flutter::EncodableValue(uname_info.release);
      platform_info[flutter::EncodableValue("sysname")] = flutter::EncodableValue(uname_info.sysname);
      platform_info[flutter::EncodableValue("machine")] = flutter::EncodableValue(uname_info.machine);
    }
    
    flutter::EncodableList capabilities;
    capabilities.push_back(flutter::EncodableValue("method_channel"));
    capabilities.push_back(flutter::EncodableValue("event_channel"));
    capabilities.push_back(flutter::EncodableValue("message_channel"));
    capabilities.push_back(flutter::EncodableValue("native_code"));
    platform_info[flutter::EncodableValue("capabilities")] = flutter::EncodableValue(capabilities);
    
    result->Success(flutter::EncodableValue(platform_info));
  } else if (method == "getData") {
    flutter::EncodableMap data;
    data[flutter::EncodableValue("data")] = arguments;
    data[flutter::EncodableValue("platform")] = flutter::EncodableValue("Linux");
    data[flutter::EncodableValue("source")] = flutter::EncodableValue("native_cpp");
    
    auto now = std::chrono::system_clock::now();
    auto timestamp = std::chrono::duration_cast<std::chrono::milliseconds>(
        now.time_since_epoch()).count();
    data[flutter::EncodableValue("timestamp")] = flutter::EncodableValue(std::to_string(timestamp));
    
    result->Success(flutter::EncodableValue(data));
  } else if (method == "sendEvent") {
    flutter::EncodableMap response;
    response[flutter::EncodableValue("status")] = flutter::EncodableValue("sent");
    response[flutter::EncodableValue("channel")] = flutter::EncodableValue(channel_name);
    result->Success(flutter::EncodableValue(response));
  } else {
    result->NotImplemented();
  }
}

}  // namespace

void FlutterPlatformChannelsPlusPluginRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  FlutterPlatformChannelsPlusPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarLinux>(registrar));
}

