--[[
Location data adapted from Clothing Sets Checklist by Spuddeh, commit a6557966068355438b86d50248d68c9c149f2a8f.
https://github.com/spuddeh/clothing-sets-checklist

MIT License

Copyright (c) 2026 Spuddeh

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
-- Three separate garments; closed source suppresses map navigation, not acquisition history.
return {{id="heist_yorinobu_clothes", kind="item", collectionQuest="quests/main_quest/prologue/q005_heist", mapDuring="quests/main_quest/prologue/q005_heist", collectionTargets={{key="coat", itemId="Items.Q005_Steel_Dragons_Coat", label="Пальто «Котэцу-но рю»", wardrobe=true, priorOwnershipFacts={"hc_finder_v1_seen_r_6"}}, {key="shirt", itemId="Items.Q005_Yorinobu_FormalShirt", label="Офисная рубашка Ёринобу", wardrobe=true}, {key="slacks", itemId="Items.Q005_Yorinobu_FormalPants", label="Брюки Ёринобу", wardrobe=true, priorOwnershipFacts={"hc_finder_v1_seen_r_7"}}}, navigationOnly=true, completeLabel="Забрано", hint="В пентхаусе Ёринобу осмотри ящики до ухода: пальто — в ванной, рубашка и брюки — в комнате.", closedHint="Для оставшихся вещей загрузи сохранение, в котором ещё доступен пентхаус «Компэки-плаза».", condition="Метка приблизительная, у ванной пентхауса.", x=-2230.0366, y=1765.6279, z=308.0}}
