# Reuse the device, pipeline and ping-pong buffers across runs.
export def openGPU
	const adapter = await navigator.gpu.requestAdapter!
	throw new Error('No WebGPU adapter available') unless adapter
	const response = await fetch('life.wgsl')
	throw new Error("Shader request failed ({response.status})") unless response.ok
	const source = await response.text!
	const device = await adapter.requestDevice!
	try
		const shader = device.createShaderModule({code: source})
		const pipeline = await device.createComputePipelineAsync({
			layout: 'auto'
			compute: {module: shader, entryPoint: 'tick'}
		})
		const size = 256 * 4
		const storage = GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST
		const table = device.createBuffer({size: 18 * 4, usage: storage})
		const buffers = [0, 1].map(do(i) device.createBuffer({size: size, usage: storage | GPUBufferUsage.COPY_SRC}))
		const groups = [0, 1].map(do(i) device.createBindGroup({
			layout: pipeline.getBindGroupLayout(0)
			entries: [
				{binding: 0, resource: {buffer: buffers[i]}}
				{binding: 1, resource: {buffer: buffers[1 - i]}}
				{binding: 2, resource: {buffer: table}}
			]
		}))
		def run rows, decisions, steps
			const cells = new Uint32Array(256)
			for i in [0...256]
				cells[i] = (rows[i >> 4] >> (i & 15)) & 1
			device.queue.writeBuffer(buffers[0], 0, cells)
			device.queue.writeBuffer(table, 0, decisions)
			const staging = device.createBuffer({size: steps * size, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ})
			try
				device.pushErrorScope('validation')
				const encoder = device.createCommandEncoder!
				for index in [0...steps]
					const pass = encoder.beginComputePass!
					pass.setPipeline(pipeline)
					pass.setBindGroup(0, groups[index % 2])
					pass.dispatchWorkgroups(2, 2)
					pass.end!
					encoder.copyBufferToBuffer(buffers[1 - index % 2], 0, staging, index * size, size)
				device.queue.submit([encoder.finish!])
				const problem = await device.popErrorScope!
				throw new Error(problem.message) if problem
				await staging.mapAsync(GPUMapMode.READ)
				const result = new Uint32Array(staging.getMappedRange!).slice!
				staging.unmap!
				return result
			finally
				staging.destroy!
		return {run, device}
	catch error
		device.destroy!
		throw error
