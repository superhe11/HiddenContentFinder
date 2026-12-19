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
-- Alternative rewards: only positively selected/spawned sources are offered.
return {{id="tarot_minor_choice", kind="quest", objective="quests/minor_quest/mq033_tarot_minor/mq033_tarot_minor/talk_to_misty", hint="Выбирая у Мисти масть для награды, учти: выдаётся одна футболка."}, {id="tarot_minor_swords", kind="item", itemId="Items.Shirt_tarot_judy", wardrobe=true, navigationOnly=true, completeLabel="Забрано", requiredFacts={{name="mq033_minor_grafitti_swords_reward", minimum=1}, {name="mq033_minor_reward_spawned", minimum=1}}, hint="Футболка с рисунком «Королева мечей»: забери выбранную награду со стола у Мисти.", condition="Метка приблизительная, у стола Мисти.", x=-1544.6549, y=1196.107, z=15.9}, {id="tarot_minor_wands", kind="item", itemId="Items.Shirt_tarot_panam", wardrobe=true, navigationOnly=true, completeLabel="Забрано", requiredFacts={{name="mq033_minor_grafitti_wands_reward", minimum=1}, {name="mq033_minor_reward_spawned", minimum=1}}, hint="Футболка с рисунком «Королева жезлов»: забери выбранную награду со стола у Мисти.", condition="Метка приблизительная, у стола Мисти.", x=-1544.6548, y=1196.1093, z=15.9}, {id="tarot_minor_cups", kind="item", itemId="Items.Shirt_tarot_river", wardrobe=true, navigationOnly=true, completeLabel="Забрано", requiredFacts={{name="mq033_minor_grafitti_cups_reward", minimum=1}, {name="mq033_minor_reward_spawned", minimum=1}}, hint="Футболка с рисунком «Король кубков»: забери выбранную награду со стола у Мисти.", condition="Метка приблизительная, у стола Мисти.", x=-1544.6762, y=1196.1042, z=15.9}, {id="tarot_minor_pentacles", kind="item", itemId="Items.Shirt_tarot_kerry", wardrobe=true, navigationOnly=true, completeLabel="Забрано", requiredFacts={{name="mq033_minor_grafitti_pentacles_reward", minimum=1}, {name="mq033_minor_reward_spawned", minimum=1}}, hint="Футболка с рисунком «Король пентаклей»: забери выбранную награду со стола у Мисти.", condition="Метка приблизительная, у стола Мисти.", x=-1544.6339, y=1196.1213, z=15.9}}
