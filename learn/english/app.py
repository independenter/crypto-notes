# -*- coding: utf-8 -*-
"""英语学习程序：配合 crypto-notes 的双语词库学习术语与语句。

运行：python -m streamlit run app.py
词库：data/terms.json（术语）、data/sentences.json（双语句子）、
     data/progress.json（已掌握记录，勾选时自动生成）。
"""

import json
import random
from pathlib import Path

import streamlit as st

HERE = Path(__file__).parent
DATA = HERE / "data"
PROGRESS_FILE = DATA / "progress.json"

st.set_page_config(
    page_title="crypto-notes 英语学习",
    page_icon=":material/school:",
    layout="centered",
)


@st.cache_data(ttl="1h")
def load(name: str):
    return json.loads((DATA / name).read_text(encoding="utf-8"))


def load_mastered() -> set[str]:
    if PROGRESS_FILE.exists():
        return set(json.loads(PROGRESS_FILE.read_text(encoding="utf-8"))["mastered"])
    return set()


def save_mastered(mastered: set[str]) -> None:
    PROGRESS_FILE.write_text(
        json.dumps({"mastered": sorted(mastered)}, ensure_ascii=False, indent=1),
        encoding="utf-8",
    )


def toggle_mastered(en: str) -> None:
    mastered = load_mastered()
    if en in mastered:
        mastered.remove(en)
    else:
        mastered.add(en)
    save_mastered(mastered)


TERMS = load("terms.json")
SENTS = load("sentences.json")
ALL_TERMS = [(c["name"], t) for c in TERMS["categories"] for t in c["terms"]]
ALL_SENTS = [(c["name"], s) for c in SENTS["categories"] for s in c["sentences"]]

# ---------- 侧边栏：模式与统计 ----------
with st.sidebar:
    st.title("crypto-notes 英语学习")
    mode = st.radio(
        "学习模式",
        [":material/menu_book: 术语表",
         ":material/quiz: 术语自测",
         ":material/translate: 双语句子"],
        label_visibility="collapsed",
        key="mode",
    )
    mode = {"术语表": "术语表", "术语自测": "术语自测", "双语句子": "双语句子"}[
        mode.split(": ", 1)[-1]
    ]
    mastered = load_mastered()
    st.caption(
        f"词库：{len(ALL_TERMS)} 个术语 ｜ {len(ALL_SENTS)} 个句子\n\n"
        f"已掌握：{len(mastered)} / {len(ALL_TERMS)}"
    )


def term_filter_controls(scope_key: str) -> tuple[list, str, bool]:
    """分类 pills + 搜索框 + 隐藏英文开关，返回 (过滤后的 (分类, 词条) 列表, 搜索词, 隐藏英文)。"""
    cats = st.pills(
        "分类",
        [c["name"] for c in TERMS["categories"]],
        selection_mode="multi",
        key=f"cats_{scope_key}",
    )
    query = st.text_input(
        "搜索术语（英文 / 中文 / 释义）",
        type="search",
        live=True,
        placeholder="如：clause、填充、sponge…",
        key=f"search_{scope_key}",
    )
    hide_en = st.toggle("隐藏英文（先看中文回想）", key=f"hide_{scope_key}")
    picked = cats or [c["name"] for c in TERMS["categories"]]
    pool = [(cn, t) for cn, t in ALL_TERMS if cn in picked]
    if query:
        q = query.lower()
        pool = [
            (cn, t)
            for cn, t in pool
            if q in t["en"].lower() or q in t["zh"] or q in t["note"].lower()
        ]
    return pool, query or "", hide_en


# ---------- 模式一：术语表 ----------
if mode == "术语表":
    st.header("术语表", icon=":material/menu_book:")
    pool, query, hide_en = term_filter_controls("browse")

    if not pool:
        st.info("没有匹配的术语，换个搜索词或分类试试。")
    else:
        st.caption(f"{len(pool)} 个术语" + ("（英文已隐藏）" if hide_en else ""))
        cols = st.columns(2)
        for i, (cat, t) in enumerate(pool):
            with cols[i % 2]:
                with st.container(border=True):
                    st.badge(cat, color="blue")
                    if hide_en:
                        st.markdown(f"**{t['zh']}**")
                        reveal = st.expander("点击显示英文", icon=":material/visibility:")
                        with reveal:
                            st.markdown(f"👉 **{t['en']}**")
                            st.caption(t["note"])
                    else:
                        st.markdown(f"**{t['en']}**")
                        st.caption(f"{t['zh']} —— {t['note']}")
                    st.checkbox(
                        "已掌握",
                        key=f"mastered_{t['en']}",
                        value=t["en"] in mastered,
                        on_change=toggle_mastered,
                        args=(t["en"],),
                    )

# ---------- 模式二：术语自测 ----------
elif mode == "术语自测":
    st.header("术语自测", icon=":material/quiz:")
    direction = st.segmented_control(
        "出题方向", ["中文 → 英文", "英文 → 中文"], key="quiz_direction"
    )
    cats = st.pills(
        "出题范围",
        [c["name"] for c in TERMS["categories"]],
        selection_mode="multi",
        key="cats_quiz",
    )
    exclude_mastered = st.toggle("只考没掌握的", value=True, key="quiz_exclude")

    picked = cats or [c["name"] for c in TERMS["categories"]]
    pool = [t for cn, t in ALL_TERMS if cn in picked]
    fresh = [t for t in pool if t["en"] not in mastered]
    learned = [t for t in pool if t["en"] in mastered]
    candidates = (fresh + learned) if exclude_mastered else (pool)
    if exclude_mastered and fresh:
        candidates = fresh[:10] + learned[: max(0, 10 - len(fresh))]

    n = min(10, len(candidates))
    if n == 0:
        st.info("可考的术语为 0：范围里没有词条，或全部已掌握。换个分类，或关掉「只考没掌握的」。")
    else:
        if "quiz" not in st.session_state or st.session_state.get("quiz_key") != (
            tuple(sorted(picked)), direction, exclude_mastered, n, len(pool)
        ):
            quiz_items = random.sample(candidates, n)
            built = []
            for q in quiz_items:
                distractors = random.sample(
                    [t for t in pool if t["en"] != q["en"]], k=min(3, len(pool) - 1)
                )
                options = [t for t in distractors] + [q]
                random.shuffle(options)
                built.append({"answer": q, "options": options})
            st.session_state.quiz = built
            st.session_state.quiz_key = (
                tuple(sorted(picked)), direction, exclude_mastered, n, len(pool)
            )

        asked = (
            (lambda t: t["zh"] + "（" + t["note"] + "）")
            if direction != "英文 → 中文"
            else (lambda t: t["en"])
        )
        correct_field = "en" if direction != "英文 → 中文" else "zh"

        score = 0
        for i, item in enumerate(st.session_state.quiz):
            ans = item["answer"]
            pick = st.radio(
                f"第 {i + 1} 题：{asked(ans)}",
                [o[correct_field] for o in item["options"]],
                key=f"quiz_q{i}",
                index=None,
                label_visibility="visible",
            )
            if pick is not None:
                if pick == ans[correct_field]:
                    score += 1
                    st.success(f"正确：{ans['en']} = {ans['zh']}")
                else:
                    st.error(f"正确答案：**{ans['en']}** = {ans['zh']}")

        answered = sum(
            1 for i in range(len(st.session_state.quiz))
            if st.session_state.get(f"quiz_q{i}") is not None
        )
        left, right = st.columns([1, 2])
        with left:
            st.metric("本轮成绩", f"{score} / {len(st.session_state.quiz)}")
        with right:
            if st.button("换一组题", icon=":material/refresh:", type="primary", key="reroll"):
                st.session_state.pop("quiz")
                st.rerun()
        if answered == len(st.session_state.quiz) and score == len(st.session_state.quiz):
            st.balloons()

# ---------- 模式三：双语句子 ----------
else:
    st.header("双语句子", icon=":material/translate:")
    cats = st.pills(
        "分类",
        [c["name"] for c in SENTS["categories"]],
        selection_mode="multi",
        key="cats_sent",
    )
    zh_first = st.toggle("先显示中文（回想英文）", key="sent_zh_first")
    picked = cats or [c["name"] for c in SENTS["categories"]]
    pool = [(cn, s) for cn, s in ALL_SENTS if cn in picked]
    st.caption(f"{len(pool)} 个句子")
    for cat, s in pool:
        with st.container(border=True):
            st.badge(cat, color="blue")
            if zh_first:
                st.markdown(f"**{s['zh']}**")
                with st.expander("显示英文原文", icon=":material/visibility:"):
                    st.markdown(f"> {s['en']}")
                    st.caption(f"语言点：{s['point']} ｜ 来源：{s['src']}")
            else:
                st.markdown(f"> {s['en']}")
                with st.expander("显示译文与语言点", icon=":material/translate:"):
                    st.markdown(f"**{s['zh']}**")
                    st.caption(f"语言点：{s['point']} ｜ 来源：{s['src']}")
