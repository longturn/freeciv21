---@meta

-- SPDX-License-Identifier: GPL-3.0-or-later
-- SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors
-- SPDX-FileCopyrightText: Freeciv Wiki contributors <https://freeciv.fandom.com/wiki/Lua_reference_manual?action=history>
-- SPDX-FileCopyrightText: XHawk87 <hawk87@hotmail.co.uk>

--  WARNING: do not attempt to change the name of the API functions.
--  They may be in use in Lua scripts in savefiles, so once released, the
--  name and signature cannot change shape even in new major versions of
--  Freeciv21, until the relevant save format version can no longer be loaded.
--  If you really like to change a function name, be sure to keep also the
--  old one running.

-- Usage references:
-- https://longturn.readthedocs.io/en/latest/Contributing/style-guide.html
-- https://luals.github.io/wiki/definition-files
-- https://luals.github.io/wiki/annotations/#documenting-types
-- https://sphinx-lua-ls.readthedocs.io/en/stable/autodoc.html#autodoc-directives
-- https://www.sphinx-doc.org/en/master/usage/restructuredtext/basics.html#rst-primer

--- Represents a nation in the game controlled by a specific player.
---
--- .. note::
---    In clients, functions that need full information about other players
---    consider technologies status of which for specific player is not known
---    to be unknown. Research information about players to which the client
---    has no direct or indirect embassy access is initialized with zeros and
---    nils. However, if embassy data source for some reason ceases to exist
---    during playing session, currently the latest data get stuck, see
---    `#2770 <https://github.com/longturn/freeciv21/issues/2770>`_
---
--- @class Player
--- @field name string The player's name.
--- @field nation Nation_Type The nation from the nation list.
--- @field is_alive boolean If the nation is currently considered alive based on the ruleset.
--- @field id Number The unique ID for this player.
--- @field team Team The player's team.
Player = {}

--- 
--- @return Number cities The number of cities currently owned by this player.
function Player:num_cities() end

--- 
--- @return Number units The number of units currently owned by this player.
function Player:num_units() end

--- 
--- @param building Building_Type The wonder to check for.
--- @return boolean present True if the player has this wonder in any city.
function Player:has_wonder(building) end

--- 
--- @return Number gold The amount of gold currently in this player's treasury.
function Player:gold() end

--- 
--- @param tech Tech_Type The advance to check for.
--- @return boolean known True if the player has this advance.
function Player:knows_tech(tech) end

--- 
--- @param player Player The other player to check against
--- @return boolean shares True if this player shares research with the given player
function Player:shares_research(tech) end

--- This will either be the name of this player or the name of their team if
--- :ref:`team_pooled_research <server-option-team-pooled-research>` is enabled.
---
--- @return string name The name of the research owner. 
function Player:research_rule_name() end

--- 
--- @return string name As :lua:obj:`Player.research_rule_name` but translated.
function Player:research_name_translation() end

--- 
--- @return Number culture The player's current culture score.
function Player:culture() end

--- .. list-table:: Player Flags
---    :header-rows: 1
---
---    * - Flag
---      - Description
---    * - "ai"
---      - Inverse of :lua:obj:`Player.is_human`.
---    * - "ScenarioReserved"
---      - Not listed on game starting screen.
---
--- @param flag string The flag to check for.
--- @return boolean present True if the player has this flag.
function Player:has_flag() end

--- 
--- @return boolean human True if this nation is controlled by a human player.
function Player:is_human()
  return not self.has_flag(self, "AI");
end

--- 
--- @return boolean exists True if this nation (still) exists in the game.
function Player:exists()
  return true
end

--- Safe iteration over each :lua:obj:`Unit` that belongs to a :lua:obj:`Player`.
function Player:units_iterate() end

--- Safe iteration over each :lua:obj:`City` that belongs to a :lua:obj:`Player`.
function Player:cities_iterate() end

--- Safe iteration over each wonder :lua:obj:`Building_Type` that belongs to a
--- :lua:obj:`Player` using a snapshot of owned wonders at the start of
--- iteration.
---
--- Version added: 3.2
function Player:wonders_iterate() end

--- Safe iteration over each :lua:obj:`Tech_Type` that belongs to a
--- :lua:obj:`Player` using a snapshot of known technologies at the start of
--- iteration.
---
--- Version added: 3.2
function Player:technologies_iterate() end

--- Represents a Team of players that are locked together as allies.
---
--- @class Team
--- @field id Number The unique ID for this team
--- @field name string The name of the team
Team = {}

--- Safe iteration over each :lua:obj:`Player` in the team.
function Team:members_iterate() end

--- Represents a city on the world map.
---
--- @class City
--- @field name string The name of the city.
--- @field owner Player The current owner of the city.
--- @field original Player The original founder of the city.
--- @field id Number The unique ID for the city.
--- @field size Number The number of citizens in this city.
--- @field tile Tile The tile this city is on.
City = {}

--- 
--- @param building Building_Type The building type to check.
--- @return boolean present True if the given building type is in this city.
function City:has_building(building) end

--- Safe iteration over each :lua:obj:`Building_Type` in the city using a
--- snapshot of buildings present at the start of the iteration.
---
--- Version added: 3.2
function City:buildings_iterate() end

--- 
--- @return Number sq-radius The square radius of the city working area.
function City:map_sq_radius() end

--- Returns whether the city would produce partisans if conquered from player
--- inspirer, taking into account original owner, nationality, and the
--- :ref:`Inspire_Partisans <effect-inspire-partisans>` effect.
--- The default :lua:obj:`_deflua_make_partisans_callback` handler treats the
--- return from this as boolean (greater than zero gives partisans), but a
--- custom handler and ruleset could give different behaviour with different
--- values of the 'Inspire_Partisans' effect.
---
--- @return Number partisans Positive if it would inspire partisans.
function City:inspire_partisans(inspirer) end

--- 
--- @return Number culture Current total culture score for this city.
function City:culture() end

--- .. note::
---    A city can be both happy and celebrating at the same time.
---
--- @return boolean happy True if the city has more happy citizens than content and no unhappy or angry citizens.
function City:is_happy() end

--- .. note::
---    A city can be both happy and celebrating at the same time.
---
--- @return boolean celebrating True if the city is currently celebrating due to being happy for more than one turn.
function City:is_celebrating() end

--- 
--- @return boolean unhappy True if the city has fewer happy citizens than unhappy, with angry citizens counting as two unhappy.
function City:is_unhappy() end

--- 
--- @return boolean gov-center True if the city is a center of government for the purpose of distance to government center calculations.
function City:is_gov_center() end

--- 
--- @return boolean capital True if the city is the nation's capital.
function City:is_capital() end

--- 
--- @return boolean exists True if the city (still) exists.
function City:exists() end

--- Represents a player's current connection to the game server.
---
--- @class Connection
--- @field id Number The unique ID of the connection.
Connection = {}

--- Represents a unit on the world map.
---
--- @class Unit
--- @field utype Unit_Type The type of unit this is.
--- @field unit_class Unit_Class The class of this unit.
--- @field owner Player The player who owns the unit.
--- @field id Number The unique ID for this unit.
--- @field tile Tile The tile the unit is currently on.
--- @field hp Number The number of hitpoints the unit currently has left.
--- @field activity_name string The activity that the unit is currently performing.
--- @field activity_count Number The number of work points that have been put into the current activity.
--- @field activity_target_name string The extra that is currently under construction, or nil.
--- @field nationality Player The nationality of the people in the unit.
--- @field moves_left Number The number of move fragments remaining.
--- @field veteran Number The veterancy level of the unit.
--- @field veteran_move_bonus Number The additional move (and work) points granted by the unit's veterancy level.
--- @field fuel Number The amount of fuel remaining.
Unit = {}

--- 
--- @return Unit unit The unit that this one is loaded on, or nil.
function Unit:transporter() end

--- 
--- @return boolean settleable True, if a settler unit can build a city here.
function Unit:is_on_possible_city_tile() end

--- 
--- @return Direction direction The current unit orientation.
function Unit:facing() end

--- .. attention::
---    Warning: If unit is going to be removed, you must use 
---    :lua:obj:`Unit.tile_link_text` instead.
---
--- @return string link-text Link string fragment to add to messages sent to client.
function Unit:link_text() end

--- 
--- @return string link-text Link string fragment to add to messages sent to client. 
function Unit:tile_link_text() end

--- 
--- @return boolean exists True, if the unit (still) exists.
function Unit:exists()
  return true
end

--- 
--- @return City home The home city of this unit, or nil.
function Unit:get_homecity()
  return find.city(self.owner, self.homecity)
end

--- 
--- @return Number hp-pct The percentage of the unit's maximum hitpoints that remain.
function Unit:hp_pct()
  return self.hp * 100 / self.utype.hp
end

--- Safe iteration over the units transported by this unit. Only iterates over
--- units directly transported by this one, if any. Does not include nested
--- units.
function Unit:cargo_iterate()
  return safe_iterate_list(private.Unit.cargo_list_head(self))
end

---
--- @return Number power The multiplier to attack and defense power granted by the unit's veterancy level.
function Unit:veteran_power_bonus() end

---
--- @return Number food The total amount of food consumed per turn in the home city.
function Unit:upkeep_food() end

---
--- @return Number shields The total amount of shields consumed per turn in the home city.
function Unit:upkeep_shields() end

---
--- @return Number gold The total amount of gold consumed per turn.
function Unit:upkeep_gold() end

---
--- @return Number citizens The total amount of unhappiness caused in the home city.
function Unit:happy_cost() end

--- Represents a tile on the world map.
---
--- .. note::
---    The native coordinate system represents the internal coordinates for a
---    tile on the server. The map coordinate system is how it appears in the
---    client based on the chosen topology. You can see both in the tile info
---    panel.
---
--- @class Tile
--- @field terrain Terrain The terrain type of this tile.
--- @field owner Player The player who owns this tile, or nil.
--- @field id Number The unique ID of this tile.
--- @field continent Number The ID of the continent this tile is on.
--- @field nat_x Number The X position of this tile on the native coordinate system.
--- @field nat_y Number The Y position of this tile on the native coordinate system.
--- @field x Number The X position of this tile on the map coordinate system.
--- @field y Number The Y position of this tile on the map coordinate system.
--- @field link_text string Link string fragment to add to messages sent to client.
Tile = {}

--- 
--- @return City city The city that is on this tile, or nil.
function Tile:city() end

--- 
--- @param center boolean True, if the center tile should be checked also.
--- @return boolean exists True if there is a city within the maximum radius a city map can ever have in Freeciv21 (not necessarily possible in the current ruleset) -- currently within 5 tiles. 
function Tile:city_exists_within_max_city_map(center) end

--- 
--- @param name string The ruleset name of any type of terrain extra.
--- @return boolean present True, if the extra is present on this tile.
function Tile:has_extra(name) end

--- 
--- @param name string The ruleset name of any base-type extra.
--- @return boolean present True, if the base is present on this tile.
function Tile:has_base(name) end

--- 
--- @param name string The ruleset name of any road-type extra.
--- @return boolean present True, if the road-type is present on this tile.
function Tile:has_road(name) end

--- The primary tile resource persists even if the terrain is changed to an
--- incompatible type, and can be recovered if the terrain is changed back.
--- This will report the name of the hidden resource in this case. Whereas
--- :lua:obj:`Tile.has_extra` will only report whether the resource is
--- currently visible.
--- @return string name The ruleset name of the primary tile resource, or nil.
function Tile:primary_resource_name() end

--- 
--- @param against Player The player to check against.
--- @return boolean enemy True, if the given player has enemies on this tile.
function Tile:is_enemy(against) end

--- 
--- @return Number units The total number of units on this tile.
function Tile:num_units() end

--- 
--- @param other Tile A different tile to check against.
--- @return Number dist The squared distance between these two tiles.
function Tile:sq_distance(other) end

--- The number of steps to get from this tile to the other tile. Diagonals
--- count as a single step.
--- @param other Tile A different tile to check against.
--- @return Number dist The distance between these two tiles.
function Tile:real_distance(other) end

--- The number of steps to get from this tile to the other tile. Diagonals
--- count as two individual steps.
--- @param other Tile A different tile to check against.
--- @return Number dist The Manhattan distance between these two tiles.
function Tile:manhattan_distance(other) end

--- Safe iteration over each :lua:obj:`Unit` on the tile.
function Tile:units_iterate()
  return safe_iterate_list(private.Tile.unit_list_head(self))
end

--- This function returns an iterator that yields tiles in a square pattern,
--- expanding outward from the current tile up to the specified radius.
---
--- In a square topology, square_iterate(1) returns 9 tiles.
---
--- @param number radius The distance from the current tile to iterate over.
--- @return function iterator An iterator function.
function Tile:square_iterate(radius) end

--- This function returns an iterator that yields tiles in a circular pattern,
--- expanding outward from the current tile up to the specified squared radius.
---
--- In a square topology, circle_iterate(1) returns 5 tiles.
---
--- @param number sq_radius The squared distance from the current tile to iterate over.
--- @return function iterator An iterator function.
function Tile:circle_iterate(sq_radius) end


--- Represents a government type for this ruleset.
---
--- @class Government
--- @field id Number The unique ID of this government type.
Government = {}

--- 
--- @return string name The name given by the ruleset.
function Government:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Government:name_translation() end

--- Represents a nation type for this ruleset.
---
--- @class Nation_Type
--- @field id Number The unique ID of this nation type.
Nation_Type = {}

--- 
--- @return string name The name given by the ruleset.
function Nation_Type:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Nation_Type:name_translation() end

--- 
--- @return string name The translation of the name in plural form.
function Nation_Type:plural_translation() end

--- Represents a type of building that can be constructed in a city in this
--- ruleset.
---
--- @class Building_Type
--- @field build_cost Number The number of shields required to construct.
--- @field id Number The unique ID of the building type.
Building_Type = {}

--- 
--- @return boolean wonder True, if this can be built once in the world or once per nation.
function Building_Type:is_wonder() end

--- 
--- @return boolean great-wonder True, if this can be built once in the world.
function Building_Type:is_great_wonder() end

--- 
--- @return boolean small-wonder True, if this can be built once per nation.
function Building_Type:is_small_wonder() end

--- 
--- @return boolean improvement True, if this can be built multiple times by a nation.
function Building_Type:is_improvement() end

--- 
--- @return string name The name given by the ruleset.
function Building_Type:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Building_Type:name_translation() end

--- 
--- @return Number cost The number of shields needed to construct this building.
function Building_Type:build_shield_cost()
  return self.build_cost
end

--- Represents a type of unit available in this ruleset.
---
--- @class Unit_Type
--- @field id Number The unique ID of the unit type.
--- @field unit_class Unit_Class The class of this unit type.
--- @field build_cost Number The number of shields required to make.
--- @field pop_cost Number The number of citizens consumed to make.
--- @field attack Number Base attack strength (0 = cannot attack.)
--- @field defense Number Base defence strength (0 = cannot defend.)
--- @field hp Number The maximum number of hitpoints.
--- @field firepower Number Number of enemy hitpoints removed per successful round of combat.
--- @field bombard_rate Number The number of rounds of bombardment.
--- @field move_rate Number The base number of move fragments that can be employed each turn.
--- @field max_veteran_level Number The maximum veteran level that units of this type can achieve.
--- @field vision_radius_sq Number The base squared vision radius.
--- @field transport_cap Number The number of passengers that can be held at once.
--- @field fuel Number The maximum fuel that can be held.
--- @field paratroopers_range Number The maximum range of a paradrop.
--- @field upkeep_food Number The base amount of food consumed per turn in the home city.
--- @field upkeep_shields Number The base amount of shields consumed per turn in the home city.
--- @field upkeep_gold Number The base amount of gold consumed per turn.
--- @field happy_cost Number The base amount of unhappiness caused in the home city.
--- @field city_slots Number The number of unit maintenance slots taken up in the home city.
--- @field city_size Number The initial number of citizens provided when founding a city.
--- @field vision_layer_name string The layer at which this unit is visible. Can be "Main", "Stealth", or "Subsurface".
Unit_Type = {}

--- 
--- @param flag_name string The name of the unit type flag to check for.
--- @return boolean present True, if this unit type has the given flag.
function Unit_Type:has_flag(flag_name) end

--- 
--- @param role_name string The name of the unit type role to check for.
--- @return boolean present True, if this unit type has the given role.
function Unit_Type:has_role(role_name) end

--- 
--- @return string name The name given by the ruleset.
function Unit_Type:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Unit_Type:name_translation() end

--- 
--- @param tile Tile The tile to check.
--- @return boolean safe True, if the unit type can normally exist on the given tile.
function Unit_Type:can_exist_at_tile(tile) end

--- 
--- @return Number cost The total shield cost to build this unit type. Same as :lua:obj:`Unit_Type.build_cost`.
function Unit_Type:build_shield_cost()
  return self.build_cost
end

--- Represents a class of unit types.
---
--- @class Unit_Class
--- @field id Number The unique ID of the unit class.
--- @field min_speed Number The minimum speed that units of this class can move at.
--- @field hp_loss_pct Number The percentage of hitpoints lost each turn that the unit is not in a city or airbase.
--- @field non_native_def_pct Number Defense power multiplier percentage when defending on non-native terrain (such as ship in harbour.)
Unit_Class = {}

--- 
--- @return string name The name given by the ruleset.
function Unit_Class:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Unit_Class:name_translation() end

--- 
--- @param flag_name string The name of the unit class flag to check for.
--- @return boolean present True, if this unit class has the given flag.
function Unit_Class:has_flag(flag_name) end

--- Represents a technological or cultural advance that a nation can research.
---
--- @class Tech_Type
--- @field id Number The unique ID of the advance.
Tech_Type = {}

--- 
--- @return string name The name given by the ruleset.
function Tech_Type:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Tech_Type:name_translation() end

--- Represents a type of terrain that may appear on the map in this ruleset.
---
--- @class Terrain
--- @field id Number The unique ID of the terrain type.
Terrain = {}

--- 
--- @return string name The name given by the ruleset.
function Terrain:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Terrain:name_translation() end

--- 
--- @return string class The localised translation of the name.
function Terrain:class_name() end

--- Represents a type of disaster that can occur for a city in this ruleset.
---
--- @class Disaster
--- @field id Number The unique ID of the disaster type.
Disaster = {}

--- 
--- @return string name The name given by the ruleset.
function Disaster:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Disaster:name_translation() end

--- Represents an achievement that a player can unlock in this ruleset.
---
--- @class Achievement
--- @field id Number The unique ID of the achievement.
Achievement = {}

--- 
--- @return string name The name given by the ruleset.
function Achievement:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Achievement:name_translation() end

--- Represents a type of action that a unit can perform in this ruleset. See :ref:`modding-ruleset-actions`
---
--- @class Action
--- @field id Number The unique ID of the action type.
Action = {}

--- 
--- @return string name The name given by the ruleset.
function Action:rule_name() end

--- 
--- @return string name The localised translation of the name.
function Action:name_translation() end

--- This module is used for game related information. 
---
--- !doctype table
--- @class game
game = {}

--- 
--- @return Number turn The current turn number, starting from 1.
function game.current_turn() end

--- 
--- @return Number year The current game year.
function game.current_year() end

--- 
--- @return Number year-fragment The current game year fragment. E.g. 8 = August.
function game.current_fragment() end

--- 
--- @return string year-text Textual representation of current calendar time.
function game.current_year_text() end

---
--- @return Number unix_timestamp The time the last turn change occurred.
function game.last_turn_change() end

---
--- @return Number unix_timestamp The time the next turn change is expected.
function game.next_turn_change() end

---
--- @return Number seconds The seconds since the last turn change.
function game.seconds_since_turn_change() end

---
--- @return Number seconds The seconds until the next turn change.
function game.seconds_to_turn_change() end

--- 
--- @return string ruleset-name Unique name of the ruleset.
function game.rulesetdir() end

--- 
--- @return string ruleset-name Human readable name of the ruleset.
function game.ruleset_name() end

--- Functions in this module are used to acquire objects for further
--- manipulation, given various kinds of identifying information. Functions are
--- overloaded so that a given object can be identified in several ways. 
---
--- !doctype table
--- @class find
find = {}

--- 
--- @param player_id_or_name Number|string The unique ID or name of the player to search for.
--- @return Player player The player with the given ID or name if they exist, or nil.
function find.player(player_id_or_name) end

--- Safe iteration over each :lua:obj:`Player` in the game.
---
--- .. note::
---    If there is a chance that a :lua:obj:`Player` is deleted during
---    iteration, it is a good idea to use :lua:obj:`~Nonexistent.exists` to
---    check it is still present before attempting to use it.
---
--- Version added: 3.2
function find.players_iterate() end

--- 
--- @param team_id_or_name Number|string The unique ID or name of the player to search for.
--- @return Team team The team with the given ID or name if they exist, or nil.
function find.team(team_id_or_name) end

--- Safe iteration over each :lua:obj:`Team` in the game.
function find.teams_iterate() end

--- 
--- @param player Player The player who owns the city, or nil for any player
--- @param city_id Number The unique ID for the city to search for
--- @return City city The city if it exists and belongs to player, or nil
function find.city(player, city_id) end

--- 
--- @param player Player The player who owns the unit, or nil for any player
--- @param unit_id Number The unique ID for the unit to search for
--- @return Unit unit The unit if it exists and belongs to player, or nil
function find.unit(player, unit_id) end

--- Looks for an existing unit that can transport unit_type at tile. Intended
--- to be used with create_unit_full, to spawn it directly into the hold of the
--- transport.
---
--- @param player Player The player who owns the transport unit
--- @param unit_type Unit_Type The unit type to search for a transport for
--- @param tile Tile The tile to search in
--- @return Unit unit The transport unit found, or nil
function find.transport_unit(player, unit_type, tile) end

--- Finds a tile based on natural coordinates.
--- @param nat_x Number The natural x-coordinate.
--- @param nat_y Number The natural y-coordinate.
--- @return Tile tile The found tile.
function find.tile(nat_x, nat_y) end

--- Finds a tile by its index.
--- @param tindex Number The index of the tile.
--- @return Tile tile The found tile.
function find.tile(tindex) end

--- Safe iteration over each :lua:obj:`Tile` in the world.
---
--- Version added: 3.2
function find.tiles_iterate() end

--- Finds a government by its name.
--- @param name string The ruleset name of the government.
--- @return Government government The found government.
function find.government(name) end

--- Finds a government by its ID.
--- @param government_id Number The ID of the government.
--- @return Government government The found government.
function find.government(government_id) end

--- Safe iteration over each :lua:obj:`Government` type in the game.
---
--- Version added: 3.2
function find.government_types_iterate() end

--- Finds a nation type by its name.
--- @param name string The ruleset name of the nation type.
--- @return Nation_Type nation The found nation type.
function find.nation_type(name) end

--- Finds a nation type by its ID.
--- @param nation_type_id Number The ID of the nation type.
--- @return Nation_Type nation The found nation type.
function find.nation_type(nation_type_id) end

--- Safe iteration over each :lua:obj:`Nation_Type` in the game.
---
--- Version added: 3.2
function find.nation_types_iterate() end

--- Finds an action by its rule name.
--- @param name string The ruleset name of the action.
--- @return Action action The found action.
function find.action(name) end

--- Finds an action by its ID. For use in loops etc. 
---
--- .. attention::
---    An action's ID may change after saving and reloading the game.
---
--- @param action_type_id Number The ID of the action.
--- @return Action action The found action.
function find.action(action_type_id) end

--- Safe iteration over each :lua:obj:`Action` in the game.
---
--- Version added: 3.2
function find.action_types_iterate() end

--- Finds a building type by its name.
--- @param name string The ruleset name of the building type.
--- @return Building_Type building The found building type.
function find.building_type(name) end

--- Finds a building type by its ID.
--- @param building_type_id Number The ID of the building type.
--- @return Building_Type building The found building type.
function find.building_type(building_type_id) end

--- Safe iteration over each :lua:obj:`Building_Type` in the game.
---
--- Version added: 3.2
function find.building_types_iterate() end

--- Finds a unit type by its name.
--- @param name string The ruleset name of the unit type.
--- @return Unit_Type unit-type The found unit type.
function find.unit_type(name) end

--- Finds a unit type by its ID.
--- @param unit_type_id Number The ID of the unit type.
--- @return Unit_Type unit_type The found unit type.
function find.unit_type(unit_type_id) end

--- Safe iteration over each :lua:obj:`Unit_Type` in the game.
function find.unit_types_iterate() end

--- Finds a unit class by its name.
--- @param name string The ruleset name of the unit class.
--- @return Unit_Class unit-class The found unit class.
function find.unit_class(name) end

--- Finds a unit class by its ID.
--- @param unit_class_id Number The ID of the unit class.
--- @return Unit_Class unit-class The found unit class.
function find.unit_class(unit_class_id) end

--- Safe iteration over each :lua:obj:`Unit_Class` in the game.
function find.unit_classes_iterate() end

--- If player is not nil, role_unit_type returns the best suitable unit this
--- player can build. If player is nil, returns first unit for that role.
--- @param role_name string The name of the role or unit type flag.
--- @param pplayer Player The owner of the unit, or nil for any player.
--- @return Unit_Type unit-type The found role unit type.
function find.role_unit_type(role_name, pplayer) end

--- Finds a tech type by its name.
--- @param name string The ruleset name of the tech type.
--- @return Tech_Type tech The found tech type.
function find.tech_type(name) end

--- Finds a tech type by its ID.
--- @param tech_type_id Number The ID of the tech type.
--- @return Tech_Type tech The found tech type.
function find.tech_type(tech_type_id) end

--- Safe iteration over each :lua:obj:`Tech_Type` in the game.
---
--- Version added: 3.2
function find.technologies_iterate() end

--- Finds a terrain by its name.
--- @param name string The ruleset name of the terrain.
--- @return Terrain terrain The found terrain.
function find.terrain(name) end

--- Finds a terrain by its ID.
--- @param terrain_id Number The ID of the terrain.
--- @return Terrain terrain The found terrain.
function find.terrain(terrain_id) end

--- Safe iteration over each :lua:obj:`Terrain_Type` in the game.
---
--- Version added: 3.2
function find.terrain_types_iterate() end


--- Calculate the current value of a 
--- :ref:`ruleset effect <modding-rulesets-effects>`. Effect names are the same
--- as in rulesets, e.g., ":ref:`effect-upkeep-free`". 
---
--- !doctype table
--- @class effects
effects = {}

--- Calculates a world effect bonus.
--- @param effect_type Effect_Type The type of effect to calculate.
--- @return Number value The value of the world effect.
function effects.world_bonus(effect_type) end

--- Calculates a player effect bonus.
--- @param pplayer Player The player to calculate the bonus for.
--- @param effect_type Effect_Type The type of effect to calculate.
--- @return Number value The value of the player effect.
function effects.player_bonus(pplayer, effect_type) end

--- Calculates a city effect bonus.
--- @param pcity City The city to calculate the bonus for.
--- @param effect_type Effect_Type The type of effect to calculate.
--- @return Number value The value of the city effect.
function effects.city_bonus(pcity, effect_type) end


--- !doctype table
--- @class direction
direction = {}

--- Turns a string like "north", "southwest", etc., into a Direction object.
--- @param str string The string representation of the direction.
--- @return Direction direction The corresponding Direction object.
function direction.str2dir(str) end

--- Returns the next counterclockwise direction in the current topology.
--- @param direction Direction The current Direction.
--- @return Direction direction The next counterclockwise Direction.
function direction.next_ccw(direction) end

--- Returns the next clockwise direction in the current topology.
--- @param direction Direction The current Direction.
--- @return Direction direction The next clockwise Direction.
function direction.next_cw(direction) end

--- Returns the opposite direction.
--- @param direction Direction The current Direction.
--- @return Direction direction The opposite Direction.
function direction.opposite(direction) end


--- Iterate over each :lua:obj:`Player` in the game.
---
--- Deprecated: 3.2 - Use :lua:obj:`find.players_iterate` instead.
function players_iterate()
  return index_iterate(find.player)
end

--- Iterate over each :lua:obj:`Tile` on the map.
---
--- Deprecated: 3.2 - Use :lua:obj:`find.tiles_iterate` instead.
function whole_map_iterate()
  return index_iterate(find.tile)
end

