import os
import re

lib_dir = "lib"

for root, dirs, files in os.walk(lib_dir):
    for file in files:
        if file.endswith(".dart"):
            path = os.path.join(root, file)
            with open(path, "r", encoding="utf-8") as f:
                content = f.read()
            
            # Replace withOpacity(x) with withValues(alpha: x)
            new_content = re.sub(r'\.withOpacity\((.*?)\)', r'.withValues(alpha: \1)', content)
            
            # Replace mounted with context.mounted in common patterns
            new_content = re.sub(r'if \(mounted\)', r'if (context.mounted)', new_content)
            new_content = re.sub(r'if \(ok && mounted\)', r'if (ok && context.mounted)', new_content)
            new_content = re.sub(r'if \(auth\.error != null && mounted\)', r'if (auth.error != null && context.mounted)', new_content)
            
            if new_content != content:
                with open(path, "w", encoding="utf-8") as f:
                    f.write(new_content)
                print(f"Fixed {path}")
