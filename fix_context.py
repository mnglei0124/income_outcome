import os
import re

lib_dir = "lib"

for root, dirs, files in os.walk(lib_dir):
    for file in files:
        if file.endswith(".dart"):
            path = os.path.join(root, file)
            with open(path, "r", encoding="utf-8") as f:
                content = f.read()
            
            # Undo previous python script changes where we made things worse for the analyzer:
            content = content.replace("if (ok && context.mounted) {", "if (!mounted) return;\n    if (ok) {")
            content = content.replace("} else if (auth.error != null && context.mounted) {", "} else if (auth.error != null) {")
            content = content.replace("if (context.mounted) {", "if (!mounted) return;\n    if (true) {")
            content = content.replace("if (context.mounted) context.go('/onboarding');", "if (!mounted) return;\n      context.go('/onboarding');")

            # Also fix bill_payment_screen:
            # context.go('/bills/receipt', extra: {
            # is at line 84 before the if(mounted). Wait.
            
            with open(path, "w", encoding="utf-8") as f:
                f.write(content)
