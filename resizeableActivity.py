import sys
import xml.etree.ElementTree as ET

manifest_file = sys.argv[1]

# 注册 Android 命名空间，防止输出时丢失前缀
ET.register_namespace('android', 'http://schemas.android.com/apk/res/android')

tree = ET.parse(manifest_file)
root = tree.getroot()
android_ns = '{http://schemas.android.com/apk/res/android}'

# 1. 修改 <application> 标签，全局启用小窗支持
app = root.find('application')
if app is not None:
    app.set(android_ns + 'resizeableActivity', 'true')
    print("[Python] 已为 <application> 添加/修改 resizeableActivity=true")

# 2. 遍历所有 <activity> 标签，确保每个 Activity 都支持小窗
activity_count = 0
for activity in root.iter('activity'):
    activity.set(android_ns + 'resizeableActivity', 'true')
    activity_count += 1

print(f"[Python] 已为 {activity_count} 个 Activity 强制启用 resizeableActivity=true")

tree.write(manifest_file, encoding='utf-8', xml_declaration=True)