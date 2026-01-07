extends Resource
class_name BaseItem

# 游戏仓库单位数据基类
enum ItemType {
	RESOURCE,   # 资源（矿石、金属等）
	WEAPON,     # 武器（激光炮、导弹等）
	MODULE,		# 模块
	BLUEPRINT,	#蓝图(舰船,战斗机,模块)
	OTHER		#其他材料
}

### 2. 导出属性（可在编辑器中配置）
@export_category("Base Item")
@export var id: StringName = "item_base"           # 唯一ID（必须全小写下划线格式）
@export var type: ItemType = ItemType.RESOURCE # 物品分类
@export var item_name: StringName = "基础物品"      # 显示名称
@export var icon: Texture2D                    # 图标（64x64像素）
@export_multiline var description: String = "" # 详细描述
@export var value_per_unit: float = 1.0  # 单位基础价值
@export var density: float = 1.0         # 密度（占用容量/unit）

@export_category("Stack Settings")
@export var stackable: bool = true     # 是否可堆叠
@export var max_stack: int = 99999       # 最大堆叠量（默认99999）

@export_category("Advanced")
@export var metadata: Dictionary = {   # 扩展元数据
	"custom_data": null
}

### 4. 序列化方法（用于存档）
func serialize() -> Dictionary:
	return {
		"id": id,
		"type": type,
		"stackable": stackable,
		"max_stack": max_stack,
		"metadata": metadata.duplicate(true)  # 深拷贝元数据
	}

static func deserialize(data: Dictionary) -> BaseItem:
	var item = BaseItem.new()
	item.id = data.get("id", "invalid_item")
	item.type = data.get("type", ItemType.RESOURCE)
	item.stackable = data.get("stackable", true)
	item.max_stack = data.get("max_stack", 99)
	item.metadata = data.get("metadata", {})
	return item

### 5. 实用方法
# 获取类型名称（用于UI显示）
func get_type_name() -> String:
	return ItemType.keys()[type].capitalize()

# 生成工具提示文本
func get_tooltip() -> String:
	return "[b]{0}[/b]\n{1}".format([item_name, description])

### 6. 验证方法
func is_valid() -> bool:
	if id.is_empty() or id.contains(" "):
		push_error("物品ID无效: ", id)
		return false
	return true
