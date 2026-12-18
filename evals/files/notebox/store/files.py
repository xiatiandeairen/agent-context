"""读写笔记文件；写入先写临时文件再改名。"""
import os


def write(path, text):
    tmp = path + ".tmp"
    with open(tmp, "w") as f:
        f.write(text)
    os.replace(tmp, path)
