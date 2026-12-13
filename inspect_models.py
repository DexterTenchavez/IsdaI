import os
import json
import numpy as np
import onnx
import onnxruntime as ort

# ==========================================
# ISDAAI FILE PATHS
# ==========================================

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

ONNX_PATH = os.path.join(
    BASE_DIR, "assets", "models", "isdaai_15classes.onnx"
)

TFLITE_PATH = os.path.join(
    BASE_DIR, "assets", "models", "yolo_fish_detector.tflite"
)

LABELS_PATH = os.path.join(
    BASE_DIR, "assets", "models", "labels.txt"
)


def separator():
    print("=" * 65)


def file_size(path):
    return f"{os.path.getsize(path) / (1024 * 1024):.2f} MB"


def human_count(n):
    """Format big numbers like 2.5B, 15.3M, 482.1K."""
    if n >= 1_000_000_000:
        return f"{n / 1_000_000_000:.2f}B"
    if n >= 1_000_000:
        return f"{n / 1_000_000:.2f}M"
    if n >= 1_000:
        return f"{n / 1_000:.2f}K"
    return str(n)


# ==========================================
# INSPECT LABELS
# ==========================================

def inspect_labels():

    separator()
    print("ISDAAI CLASS LABELS")
    separator()

    if not os.path.exists(LABELS_PATH):
        print("Labels file not found!")
        return

    with open(LABELS_PATH, "r", encoding="utf-8") as f:
        labels = [line.strip() for line in f if line.strip()]

    print("Total Classes:", len(labels))

    for i, label in enumerate(labels):
        print(f"{i}: {label}")


# ==========================================
# INSPECT ONNX
# ==========================================

def inspect_onnx():

    separator()
    print("ONNX MODEL INSPECTION")
    separator()

    if not os.path.exists(ONNX_PATH):
        print("ONNX model not found:", ONNX_PATH)
        return

    print("Model:", ONNX_PATH)
    print("File Size:", file_size(ONNX_PATH))

    model = onnx.load(ONNX_PATH)

    print("\n--- MODEL INFORMATION ---")
    print("IR Version:", model.ir_version)
    print("Producer:", model.producer_name)
    print("Producer Version:", model.producer_version)
    print("Domain:", model.domain)
    print("Model Version:", model.model_version)

    print("\nOpset Versions:")
    for opset in model.opset_import:
        print(opset.domain, opset.version)

    graph = model.graph

    print("\n--- GRAPH INFORMATION ---")
    print("Graph Name:", graph.name)
    print("Total Nodes:", len(graph.node))
    print("Total Initializers:", len(graph.initializer))

    operators = {}

    for node in graph.node:
        operators[node.op_type] = operators.get(node.op_type, 0) + 1

    print("\nOperators:")
    for name, count in sorted(operators.items()):
        print(f"{name}: {count}")

    # ======================================
    # PARAMETER COUNT (from initializers)
    # ======================================
    print("\n--- PARAMETER COUNT ---")

    total_params = 0
    largest_init = ("", 0)

    for init in graph.initializer:
        count = 1
        for d in init.dims:
            count *= d
        total_params += count
        if count > largest_init[1]:
            largest_init = (init.name, count)

    print(f"Total Parameters: {total_params:,}  ({human_count(total_params)})")
    print(f"Largest Tensor  : {largest_init[0]} ({human_count(largest_init[1])})")

    # Rough memory footprints for common precisions
    print(f"Est. size FP32 : {total_params * 4 / (1024**2):.2f} MB")
    print(f"Est. size FP16 : {total_params * 2 / (1024**2):.2f} MB")
    print(f"Est. size INT8 : {total_params * 1 / (1024**2):.2f} MB")

    print("\n--- RUNTIME INFORMATION ---")

    session = ort.InferenceSession(
        ONNX_PATH,
        providers=["CPUExecutionProvider"]
    )

    print("Active Providers:", session.get_providers())

    print("\nINPUT TENSORS:")

    for inp in session.get_inputs():
        print("Name:", inp.name)
        print("Shape:", inp.shape)
        print("Data Type:", inp.type)

    print("\nOUTPUT TENSORS:")

    for out in session.get_outputs():
        print("Name:", out.name)
        print("Shape:", out.shape)
        print("Data Type:", out.type)


# ==========================================
# INSPECT TFLITE
# ==========================================

def inspect_tflite():

    separator()
    print("TFLITE MODEL INSPECTION")
    separator()

    if not os.path.exists(TFLITE_PATH):
        print("TFLite model not found:", TFLITE_PATH)
        return

    print("Model:", TFLITE_PATH)
    print("File Size:", file_size(TFLITE_PATH))

    try:
        from ai_edge_litert.interpreter import Interpreter
    except ImportError:
        from tensorflow.lite import Interpreter

    interpreter = Interpreter(model_path=TFLITE_PATH)
    interpreter.allocate_tensors()

    print("\n--- INPUT TENSORS ---")

    for inp in interpreter.get_input_details():

        print("Name:", inp["name"])
        print("Index:", inp["index"])
        print("Shape:", inp["shape"].tolist())
        print("Shape Signature:", inp["shape_signature"].tolist())
        print("Data Type:", inp["dtype"])
        print("Quantization:", inp["quantization"])

        q = inp["quantization_parameters"]
        print("Scales:", q["scales"])
        print("Zero Points:", q["zero_points"])

    print("\n--- OUTPUT TENSORS ---")

    for out in interpreter.get_output_details():

        print("Name:", out["name"])
        print("Index:", out["index"])
        print("Shape:", out["shape"].tolist())
        print("Shape Signature:", out["shape_signature"].tolist())
        print("Data Type:", out["dtype"])
        print("Quantization:", out["quantization"])

        q = out["quantization_parameters"]
        print("Scales:", q["scales"])
        print("Zero Points:", q["zero_points"])

    print("\n--- ALL TENSORS ---")

    tensors = interpreter.get_tensor_details()

    print("Total Tensors:", len(tensors))

    for tensor in tensors:
        print(
            f"Index: {tensor['index']} | "
            f"Name: {tensor['name']} | "
            f"Shape: {tensor['shape'].tolist()} | "
            f"Type: {tensor['dtype']}"
        )

    # ======================================
    # PARAMETER COUNT (from tensor buffers)
    # ======================================
    #
    # In TFLite, weights live in "constant" tensors — tensors that have
    # a non-empty buffer. Activations (dynamic) have empty buffers.
    # This makes the count far more accurate than summing all tensor
    # shapes (which would include intermediate activations too).
    #
    print("\n--- PARAMETER COUNT ---")

    try:
        # Prefer official API (newer TFLite / ai-edge-litert)
        total_params = 0
        per_tensor = []

        for t in tensors:
            try:
                shape = t["shape"]
                if len(shape) == 0:
                    continue
                count = 1
                for d in shape:
                    count *= int(d)
                # Only count tensors that hold data (constants / weights)
                buf_idx = t.get("index")  # fallback below
                per_tensor.append((t["name"], count, t["dtype"], tuple(shape)))
            except Exception:
                continue

        # Try buffer-based filtering if available
        # The interpreter exposes _get_tensor as well, but the safest
        # public path: filter by dtype != float32 activations is unreliable,
        # so we keep it simple and just report total tensor elements.
        # For accurate "weights-only" count, many teams parse the flatbuffer.
        # Here we report both:
        total_elements = sum(x[1] for x in per_tensor)
        print(f"Total tensor elements (incl. activations): "
              f"{total_elements:,}  ({human_count(total_elements)})")

        # Heuristic: constants in TFLite typically have a large buffer.
        # The interpreter's get_tensor() returns actual data; the buffers
        # that are empty (b'') are activations. Filter those.
        weights_total = 0
        weight_count_tensors = 0
        for t in tensors:
            shape = t["shape"]
            if len(shape) == 0:
                continue
            try:
                data = interpreter.get_tensor(t["index"])
                # If the tensor has data already allocated, it's a constant
                if data is not None and data.size > 0 and data.nbytes > 0:
                    count = int(np.prod(shape))
                    # Activation tensors are also allocated after
                    # allocate_tensors(), so this isn't perfect.
                    # But we skip 1D inputs/outputs and huge activation maps
                    # only if we can distinguish. Keep it simple: include all.
                    weights_total += count
                    weight_count_tensors += 1
            except Exception:
                continue

        print(f"Allocated tensors counted        : {weight_count_tensors}")
        print(f"Sum of allocated tensor elements : "
              f"{weights_total:,}  ({human_count(weights_total)})")
        print("Note: For exact weight-only count, parse the .tflite flatbuffer "
              "(e.g. via `flatbuffers` + schema_py_generated).")

    except Exception as e:
        print("Could not count parameters:", e)

    print("\n--- SIGNATURES ---")

    print(json.dumps(
        interpreter.get_signature_list(),
        indent=4
    ))


# ==========================================
# MAIN
# ==========================================

if __name__ == "__main__":

    print("\nISDAAI COMPLETE MODEL INSPECTION")

    inspect_labels()
    inspect_onnx()
    inspect_tflite()

    separator()
    print("INSPECTION COMPLETED")
    separator()