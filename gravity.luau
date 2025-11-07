--!native

local run_service = game:GetService("RunService")
local asset_service = game:GetService("AssetService")

local clamp = function(x: number, min: number, max: number): number
	return math.max(min, math.min(x, max))
end

local image_label = script.Parent

local image_size = Vector2.new(clamp(1024, 0, image_label.Size.X.Offset), clamp(1024, 0, image_label.Size.Y.Offset))
local editable_image = asset_service:CreateEditableImage({Size = image_size})

local buffer_size = image_size.X * image_size.Y * 4
local image_buffer = buffer.create(buffer_size)

local fps_limit = 60
local frame_time = 1 / fps_limit
local last_render = time()

-- [1] - x, [2] - y
local objects = {
	first = {
		position = {image_size.X / 2, image_size.Y / 2},
		radius = 25,
		velocity = {0, 0},
	},
	second = {
		position = {image_size.X / 2, image_size.Y / 2 - 100},
		radius = 25,
		velocity = {0, 0},
	}
}

local connection
connection = run_service.RenderStepped:Connect(function(dt)
	local render_time = time()
	if render_time - last_render < frame_time then return end
	last_render = render_time
	
	for i = 0, buffer_size - 4, 4 do
		buffer.writeu8(image_buffer, i + 3, 0)
	end
	
	editable_image:WritePixelsBuffer(Vector2.zero, image_size, image_buffer)
	
	editable_image:DrawCircle(Vector2.new(objects.first.position[1], objects.first.position[2]), objects.first.radius, Color3.fromRGB(161, 117, 255), 0, Enum.ImageCombineType.AlphaBlend)
	editable_image:DrawCircle(Vector2.new(objects.second.position[1], objects.second.position[2]), objects.second.radius, Color3.fromRGB(71, 255, 194), 0, Enum.ImageCombineType.AlphaBlend)
	
	for k,v in objects do
		v.position[1] += v.velocity[1]
		v.position[2] += v.velocity[2]
		
		v.velocity[1] += 9.81 / 20
		v.velocity[2] += 9.81 / 20
		
		if v.position[2] + v.radius > image_size.Y or v.position[2] - v.radius < 0  then
			v.velocity[2] *= -.95
		end
		if v.position[1] + v.radius > image_size.X or v.position[1] - v.radius < 0 then
			v.velocity[1] *= -.95
		end
	end
	
	image_label.ImageContent = Content.fromObject(editable_image)
end)
