-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- MaNGOS is a full featured server for World of Warcraft, supporting
-- the following clients: 1.12.x, 2.4.3, 3.3.5a, 4.3.4a and 5.4.8
--
-- Copyright (C) 2005-2026 MaNGOS <https://www.getmangos.eu>
--
-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.
--
-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
-- GNU General Public License for more details.
--
-- You should have received a copy of the GNU General Public License
-- along with this program. If not, see <https://www.gnu.org/licenses/>.
--
-- World of Warcraft, and all World of Warcraft or Warcraft art, images,
-- and lore are copyrighted by Blizzard Entertainment, Inc.

-- ----------------------------------------------------------------
-- This is an attempt to create a full transactional MaNGOS update
-- Now compatible with newer MySql Databases (v1.5)
-- ----------------------------------------------------------------
DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `update_mangos`()
BEGIN
    DECLARE bRollback BOOL  DEFAULT FALSE ;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET `bRollback` = TRUE;

    -- Current Values (TODO - must be a better way to do this)
    SET @cCurVersion := (SELECT `version` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurStructure := (SELECT `structure` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurContent := (SELECT `content` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);

    -- Expected Values
    SET @cOldVersion = '22';
    SET @cOldStructure = '10';
    SET @cOldContent = '005';
    SET @cOldDescription = 'Vashjir_Ghost_Seahorse';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '10';
    SET @cNewContent = '006';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'Baradin_Hold';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Baradin Hold: Argaloth, Occu''thar and instance scripts, Alizabal texts, Eyestalk passengers, Disciple of Hate EventAI, floating Eye of Occu''thar';

    -- Evaluate all settings
    SET @cCurResult := (SELECT `description` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version`
        WHERE `version` = @cOldVersion
          AND `structure` = @cOldStructure
          AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version`
        WHERE `version` = @cNewVersion
          AND `structure` = @cNewStructure
          AND `content` = @cNewContent);

    IF (@cCurVersion = @cOldVersion
        AND @cCurStructure = @cOldStructure
        AND @cCurContent = @cOldContent
        AND @cCurResult = @cOldResult
        AND @cOldResult = @cOldDescription) THEN
        -- APPLY UPDATE
        START TRANSACTION;
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
        -- -- PLACE UPDATE SQL BELOW -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

        -- Baradin Hold (map 757): bind the ScriptDev3 scripts for the instance,
        -- Alizabal's intro trigger, Argaloth, Occu'thar and their helpers.
        -- boss_alizabal is already bound.
        DELETE FROM `script_binding` WHERE `ScriptName` IN ('instance_baradin_hold', 'at_alizabal_intro', 'boss_argaloth',
            'npc_fel_flames', 'boss_occuthar', 'npc_occuthar_focus_fire', 'npc_eye_of_occuthar');
        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (10, 'instance_baradin_hold', 757, 0),
        (3, 'at_alizabal_intro', 7246, 0),          -- just inside Alizabal's door
        (0, 'boss_argaloth', 47120, 0),
        (0, 'npc_fel_flames', 47829, 0),
        (0, 'boss_occuthar', 52363, 0),
        (0, 'npc_occuthar_focus_fire', 52369, 0),   -- the Eyestalk that marks a Focused Fire spot
        (0, 'npc_eye_of_occuthar', 52389, 0);

        -- Alizabal's texts move to the map's own range (-1757xxx) and get
        -- their sounds; the skewer raid emote is new.
        DELETE FROM `script_texts` WHERE `entry` BETWEEN -1999941 AND -1999927;
        DELETE FROM `script_texts` WHERE `entry` BETWEEN -1757015 AND -1757000;
        INSERT INTO `script_texts` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (-1757000, 'How I HATE this place. My captors may be long-dead, but don''t think I won''t take it all out on you miserable treasure-hunters.', 25779, 1, 0, 0, 'alizabal SAY_INTRO'),
        (-1757001, 'I hate adventurers.', 25777, 1, 0, 0, 'alizabal SAY_AGGRO'),
        (-1757002, 'Feel my hatred!', 25787, 1, 0, 0, 'alizabal SAY_SEETHING_HATE_1'),
        (-1757003, 'My hate will consume you!', 25789, 1, 0, 0, 'alizabal SAY_SEETHING_HATE_2'),
        (-1757004, 'My hatred burns!', 25788, 1, 0, 0, 'alizabal SAY_SEETHING_HATE_3'),
        (-1757005, 'Alizabal skewers $N to the ground.', 0, 3, 0, 0, 'alizabal EMOTE_SKEWER'),
        (-1757006, 'I hate armor.', 25785, 1, 0, 0, 'alizabal SAY_SKEWER_1'),
        (-1757007, 'I hate martyrs.', 25786, 1, 0, 0, 'alizabal SAY_SKEWER_2'),
        (-1757008, 'I hate standing still.', 25791, 1, 0, 0, 'alizabal SAY_BLADE_DANCE_1'),
        (-1757009, 'I hate you all!', 25790, 1, 0, 0, 'alizabal SAY_BLADE_DANCE_2'),
        (-1757010, 'I hate mercy.', 25783, 1, 0, 0, 'alizabal SAY_SLAY_1'),
        (-1757011, 'I still hate you.', 25781, 1, 0, 0, 'alizabal SAY_SLAY_2'),
        (-1757012, 'Do you hate me? Good.', 25782, 1, 0, 0, 'alizabal SAY_SLAY_3'),
        (-1757013, 'I didn''t hate that.', 25784, 1, 0, 0, 'alizabal SAY_SLAY_4'),
        (-1757014, 'I hate... every one of you...', 25778, 1, 0, 0, 'alizabal SAY_DEATH'),
        (-1757015, 'I hate incompetent raiders.', 25780, 1, 0, 0, 'alizabal SAY_WIPE');

        -- Alizabal's door was spawned for 10-man only, and players could
        -- open it themselves: give it the 25-man spawn and the same
        -- faction and flags as Argaloth's and Occu'thar's doors.
        UPDATE `gameobject` SET `spawnMask` = 15 WHERE `guid` = 207849 AND `id` = 209849;
        UPDATE `gameobject_template` SET `faction` = 114, `flags` = 32 WHERE `entry` = 209849;

        -- Fel Flames (Argaloth's Fel Firestorm) burn with Fel Flames
        -- (88999). At level 1 nearly all of it missed level 85 players, so
        -- they get Argaloth's level; nobody can target or attack them.
        UPDATE `creature_template` SET `MinLevel` = 88, `MaxLevel` = 88, `UnitFlags` = 33554434 WHERE `Entry` = 47829;

        -- Occu'thar's seven Eyestalks ride his back as vehicle passengers
        -- (seats 0-6 of vehicle 1598) instead of standing there as loose
        -- spawns; the script makes them cast Focused Fire and the Eyes.
        -- The two placed Focused Fire Eyestalks (52369) go too: the script
        -- summons one wherever Focused Fire lands.
        DELETE FROM `creature_addon` WHERE `guid` IN (332369, 332370, 332371, 332372, 332373, 332374, 332375, 332394, 332544);
        DELETE FROM `creature` WHERE `guid` IN (332369, 332370, 332371, 332372, 332373, 332374, 332375) AND `id` = 52368;
        DELETE FROM `creature` WHERE `guid` IN (332394, 332544) AND `id` = 52369;
        DELETE FROM `vehicle_accessory` WHERE `vehicle_entry` = 52363;
        INSERT INTO `vehicle_accessory` (`vehicle_entry`, `seat`, `accessory_entry`, `comment`) VALUES
        (52363, 0, 52368, 'Occu''thar - Eyestalk'),
        (52363, 1, 52368, 'Occu''thar - Eyestalk'),
        (52363, 2, 52368, 'Occu''thar - Eyestalk'),
        (52363, 3, 52368, 'Occu''thar - Eyestalk'),
        (52363, 4, 52368, 'Occu''thar - Eyestalk'),
        (52363, 5, 52368, 'Occu''thar - Eyestalk'),
        (52363, 6, 52368, 'Occu''thar - Eyestalk');

        -- Disciple of Hate (Alizabal's trash, 4.3.2): Run Through on its
        -- target every 15 sec, Whirl of Blades every 25 sec, in both raid
        -- sizes (event flags: repeatable, difficulty 0 and 1). The instance
        -- script despawns them once Alizabal is dead.
        UPDATE `creature_template` SET `AIName` = 'EventAI' WHERE `Entry` = 56350;
        DELETE FROM `creature_ai_scripts` WHERE `creature_id` = 56350;
        INSERT INTO `creature_ai_scripts` (`id`, `creature_id`, `event_type`, `event_inverse_phase_mask`, `event_chance`, `event_flags`,
            `event_param1`, `event_param2`, `event_param3`, `event_param4`,
            `action1_type`, `action1_param1`, `action1_param2`, `action1_param3`,
            `action2_type`, `action2_param1`, `action2_param2`, `action2_param3`,
            `action3_type`, `action3_param1`, `action3_param2`, `action3_param3`, `comment`) VALUES
        (5635001, 56350, 0, 0, 100, 7, 15000, 15000, 15000, 15000, 11, 105859, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Disciple of Hate - Cast Run Through'),
        (5635002, 56350, 0, 0, 100, 7, 25000, 25000, 25000, 25000, 11, 105855, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'Disciple of Hate - Cast Whirl of Blades');

        -- The Eye of Occu'thar floating over the hall (56372) gets its eye
        -- visual and the Eyes of Occu'thar melee proc, as in TrinityCore's
        -- sniffed spawns. (The fifteen lying about it, 56369, already spawn
        -- as corpses.)
        DELETE FROM `creature_template_addon` WHERE `entry` = 56372;
        INSERT INTO `creature_template_addon` (`entry`, `mount`, `bytes1`, `b2_0_sheath`, `b2_1_pvp_state`, `emote`, `moveflags`, `auras`) VALUES
        (56372, 0, 50331648, 1, 0, 0, 0, '96995 97004');  -- hovering; Eye of Occu'thar Visual, Eyes of Occu'thar

        -- -- PLACE UPDATE SQL ABOVE -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

        -- If we get here ok, commit the changes
        IF bRollback = TRUE THEN
            ROLLBACK;
            SHOW ERRORS;
            SELECT '* UPDATE FAILED *' AS `===== Status =====`,@cCurResult AS `===== DB is on Version: =====`;
        ELSE
            -- Keep the change and its version marker atomic.
            INSERT INTO `db_version` VALUES (@cNewVersion, @cNewStructure, @cNewContent, @cNewDescription, @cNewComment);
            IF bRollback = TRUE THEN
                ROLLBACK;
                SHOW ERRORS;
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,@cCurResult AS `===== DB is on Version: =====`;
            ELSE
                COMMIT;
                SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version`=@cNewVersion AND `structure`=@cNewStructure AND `content`=@cNewContent);
                SELECT '* UPDATE COMPLETE *' AS `===== Status =====`,@cNewResult AS `===== DB is now on Version =====`;
            END IF;
        END IF;
    ELSE    -- Current version is not the expected version
        IF (@cCurVersion = @cNewVersion
            AND @cCurStructure = @cNewStructure
            AND @cCurContent = @cNewContent
            AND @cCurResult = @cNewResult
            AND @cNewResult = @cNewDescription) THEN    -- Does the current version match the new version
            SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cCurResult AS `===== DB is already on Version =====`;
        ELSE    -- Current version is not one related to this update
            IF(@cCurResult IS NULL) THEN    -- Something has gone wrong
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,'Unable to locate DB Version Information' AS `============= Error Message =============`;
            ELSE
                IF(@cOldResult IS NULL) THEN    -- Something has gone wrong
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SET @cOldResult = CONCAT('Rel',@cOldVersion, '_', @cOldStructure, '_', @cOldContent, ' - ','IS NOT APPLIED');
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cOldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                ELSE
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cOldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                END IF;
            END IF;
        END IF;
    END IF;
END $$

DELIMITER ;

-- Execute the procedure
CALL update_mangos();

-- Drop the procedure
DROP PROCEDURE IF EXISTS `update_mangos`;
