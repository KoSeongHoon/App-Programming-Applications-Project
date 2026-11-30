#!/usr/bin/env python3
# -*- coding: utf-8 -*-

with open('index.html', 'r', encoding='utf-8') as f:
    content = f.read()

# WBS 슬라이드의 마지막 </div>를 하나 제거
# 문제: </div></div></div></div> (4개)
# 수정: </div></div></div> (3개)
content = content.replace(
    '</table></div></div></div></div>        <div class="slide"><div class="slide-content"><div class="slide-label">04 — 사용자',
    '</table></div></div></div>        <div class="slide"><div class="slide-content"><div class="slide-label">04 — 사용자'
)

with open('index.html', 'w', encoding='utf-8') as f:
    f.write(content)

print("HTML structure fixed - closing tags corrected")
