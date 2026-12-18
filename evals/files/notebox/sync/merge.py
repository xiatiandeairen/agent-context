"""比较两边的笔记，返回要写入的结果；不做 IO。"""


def merge(left, right):
    out = dict(left)
    for key, note in right.items():
        if key in out and out[key] != note:
            out[key + ".conflict"] = note
        else:
            out[key] = note
    return out
