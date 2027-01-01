; ROM bank table for the five languages, indexed by wLanguage (0=En, 1=Es, 2=It, 3=De, 4=Fr).
LanguageTextBanks:
	db BANK(TextEn_PasswordPrompt) ; En
	db BANK(TextEs_PasswordPrompt) ; Es
	db BANK(TextIt_PasswordPrompt) ; It
	db BANK(TextDe_PasswordPrompt) ; De
	db BANK(TextFr_PasswordPrompt) ; Fr
