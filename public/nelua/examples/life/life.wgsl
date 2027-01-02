// One invocation per cell. Bend supplies the lookup table for the selected rule.
@group(0) @binding(0) var<storage, read> inputData: array<u32>;
@group(0) @binding(1) var<storage, read_write> outputCells: array<u32>;

@group(0) @binding(2) var<storage, read> decisions: array<u32>;

fn cell(x: u32, y: u32) -> u32 {
  return inputData[(y & 15u) * 16u + (x & 15u)];
}

@compute @workgroup_size(8, 8)
fn tick(@builtin(global_invocation_id) id: vec3<u32>) {
  let alive = cell(id.x, id.y);
  var total = 0u;
  for (var dy = 15u; dy <= 17u; dy++) {
    for (var dx = 15u; dx <= 17u; dx++) {
      total += cell(id.x + dx, id.y + dy);
    }
  }
  let neighbors = total - alive;
  outputCells[id.y * 16u + id.x] = decisions[9u * alive + neighbors];
}
