extends Node

signal spawn(node, gpos)

signal slowdown_started()
signal slowdown_over()
signal tagged(gpos)
signal returned(count, gpos)

signal shake(power)
signal enemy_killed()
signal defeated(data)
signal player_hurt()

signal game_over()

signal reset()
signal start()
signal env_changed()

signal mod_changed(mod)

signal upgrade_offer()
signal upgrade_picked(id)

signal drop(gpos, kind)
signal boss_killed(gpos)
signal edge_spent(id)
signal toast(text, detail, icon)
signal contract_started(contract)
signal contract_over(contract, won)
signal shop_open(visit)
signal announce(text)
signal popup(text, gpos, color)
