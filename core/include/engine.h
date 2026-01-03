#ifndef WORKFLOW_ENGINE_H
#define WORKFLOW_ENGINE_H

#ifdef _WIN32
#define API_EXPORT __declspec(dllexport)
#else
#define API_EXPORT
#endif

#ifdef __cplusplus
extern "C" {
#endif

typedef void *WorkflowEngineHandle;

// Create and destroy engine
API_EXPORT WorkflowEngineHandle workflow_engine_create();

API_EXPORT void workflow_engine_destroy(WorkflowEngineHandle handle);

// Execute command (takes JSON, returns JSON)
API_EXPORT const char *workflow_engine_execute(WorkflowEngineHandle handle,
                                               const char *command_json);

// Get full state (returns JSON)
API_EXPORT const char *workflow_engine_get_state(WorkflowEngineHandle handle);

// Free strings returned by engine
API_EXPORT void workflow_engine_free_string(const char *str);

#ifdef __cplusplus
}
#endif

#endif // WORKFLOW_ENGINE_H
