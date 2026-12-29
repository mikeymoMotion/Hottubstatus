<?php
// Settings for the hot tub site. Upload this file to your Bluehost HOME folder
// (the top folder in File Manager, the one that contains public_html), named
// hottub-settings.php. Never put it inside public_html, and never put the real
// values on GitHub.
//
// Replace each placeholder line below. No quotes needed, any characters are fine.
if (!defined('HOTTUB_SETTINGS')) exit;

// Your admin password, for the lock in the corner of the site:
$ADMIN_PASSWORD = <<<'PASSWORD'
change-me
PASSWORD;

// Your Anthropic API key, used to count drinks in fridge photos:
$ANTHROPIC_API_KEY = <<<'KEY'
paste-your-anthropic-api-key-here
KEY;

// The fridge camera's password (the same as camera_key on the Raspberry Pi):
$DEVICE_KEY = <<<'KEY'
change-me-too
KEY;

// Who gets the "We're coming!" text. One person per line, as Name: phone number
$HOST_PHONES = <<<'PHONES'
Mike: your-number
Katie: her-number
PHONES;
