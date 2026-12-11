from PIL import Image
import os

os.makedirs("assets/splash", exist_ok=True)

logo = Image.open("assets/logo/logo_isdaai.png").convert("RGBA")

SIZE = 1152                  # Android 12 splash canvas
target = int(SIZE * 0.45)    # logo must fit inside the circle in the middle

logo.thumbnail((target, target), Image.LANCZOS)
canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
canvas.paste(logo, ((SIZE - logo.width) // 2, (SIZE - logo.height) // 2), logo)
canvas.save("assets/splash/splash_icon.png")
print("saved assets/splash/splash_icon.png")