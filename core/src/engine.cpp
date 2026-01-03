#include "engine.h"
#include <cstring>
#include <string>

// Simple engine implementation
class WorkflowEngine {
public:
  std::string execute(const std::string &command) {
    // Parse command and update state (simplified)
    // For MVP, just echo back with node count
    node_count_++;
    return "{\"success\": true, \"node_count\": " +
           std::to_string(node_count_) + "}";
  }

  std::string getState() {
    return "{\"nodes\": [], \"edges\": [], \"node_count\": " +
           std::to_string(node_count_) + "}";
  }

private:
  int node_count_ = 0;
};

// Helper to copy std::string to C string
static char *string_to_c_str(const std::string &str) {
  char *result = new char[str.length() + 1];
  std::strcpy(result, str.c_str());
  return result;
}

// C API implementation
WorkflowEngineHandle workflow_engine_create() { return new WorkflowEngine(); }

void workflow_engine_destroy(WorkflowEngineHandle handle) {
  delete static_cast<WorkflowEngine *>(handle);
}

const char *workflow_engine_execute(WorkflowEngineHandle handle,
                                    const char *command_json) {
  auto *engine = static_cast<WorkflowEngine *>(handle);
  std::string result = engine->execute(command_json);
  return string_to_c_str(result);
}

const char *workflow_engine_get_state(WorkflowEngineHandle handle) {
  auto *engine = static_cast<WorkflowEngine *>(handle);
  std::string result = engine->getState();
  return string_to_c_str(result);
}

void workflow_engine_free_string(const char *str) { delete[] str; }
