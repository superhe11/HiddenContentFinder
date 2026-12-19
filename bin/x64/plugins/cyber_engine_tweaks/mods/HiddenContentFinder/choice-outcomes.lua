-- Choice cards whose untilFact is the outcome the hint asks for: once the game sets that fact,
-- the choice was made and the card is done (checked 01.12 against each hint).
-- Not listed: c_lizzy_truth_choice (mq019_05_recording_sent does not clearly match "tell the truth").
return {
  c_barry_optional_talk = true,              -- mq010_asked_about_andrew
  c_johnny_choice = true,                    -- sq032_johnny_friend
  c_claire_hidden_resolution_choice = true,  -- sq024_continue_but_wont_kill_sampson
  c_amikiri_prepare_gigs = true,             -- mq019_01_whos_he (talked to Lizzy first)
  c_amikiri_prepare_suit = true,             -- mq019_01_whos_he
  c_jackie_tuned_arch_meet = true,           -- q003_jackie_motorcycle_upgraded
  c_jackie_tuned_arch_talk = true,           -- q003_jackie_motorcycle_upgraded
  c_malina_mobile_choice = true,             -- mq303_finale_sisters
  c_bonewrecker_choice = true,               -- sq027_panam_ratted_out
  c_skippy_use = true,                       -- mq007_skippy_aim_at_head
}
