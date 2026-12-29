# Hot Tub Status

A dead-simple page that shows **READY** (warm gradient + steam) or **NOT READY** (cool gradient), big and centered.

The whole site is one file: [`public/index.php`](public/index.php). It runs on any regular PHP web host (Bluehost, etc.). No database and nothing to install.

## Put it on Bluehost

Two files: `index.php` is the site, and `hottub-settings.php` holds your passwords, API key and phone numbers.

1. In Bluehost, open **File Manager**.
2. **The settings file:** go to your **home folder**, the top folder, the one that *contains* `public_html` (not inside it). Upload [`settings.example.php`](settings.example.php) there and rename it to **`hottub-settings.php`**. Edit it and replace the placeholder lines with your real values. No quotes needed, and any characters are fine:
   ```php
   $ADMIN_PASSWORD = <<<'PASSWORD'
   your-password-here
   PASSWORD;
   ```
   Anything you haven't set up yet can stay as a placeholder; that part of the site just stays off.
3. **The site:** go to your site's **Document Root** folder (shown on the site's settings page). Delete anything already there (e.g. an `index.php` or `default.html`) and upload `index.php`. It needs no editing, so updates are just a re-upload.
4. Visit your site. It starts as **NOT READY**.

### Why two files

The settings live outside `public_html`, where the web can't reach them at all, and `index.php` has no secrets in it. Even if the web host ever showed the code of `index.php` by mistake, there's nothing in it to steal, and you can share or re-upload it without risk. Never put the real values on GitHub; this repository is public.

## Changing the status

1. Click the faint 🔒 in the bottom-right corner.
2. Enter your password.
3. A **Ready** switch appears. Flip it.

Your browser remembers the password, so next time the switch is already there. Everyone else only sees the status (open pages refresh every 15 seconds). The server rejects changes without the password.

The status is saved to `status.json` next to `index.php`. PHP creates it the first time you flip the switch.

## We're coming!

A **We're coming!** button under the status lets friends tell you they're on their way. They enter their name, how many people are coming and what time they'll arrive (or tap 15 minutes to 2 hours), plus an optional note. Tapping **Text** opens their phone's Messages app with a group text to you both, already written, e.g.:

> Hi, it's Sarah! 3 of us are coming over for the hot tub, around 7:45 PM (in about an hour). Bringing chips & salsa

They just tap send. It comes from their own number, so you can reply. If their phone doesn't open a group text, after a few seconds they get links to text each of you separately.

### Setting it up

In `hottub-settings.php` on Bluehost, replace the two lines under `$HOST_PHONES` with your names and numbers, one person per line, as `Name: number`:

```php
$HOST_PHONES = <<<'PHONES'
Mike: 555-201-4477
Katie: 555-201-9900
PHONES;
```

Any format works for the number. 10-digit numbers are treated as US numbers. Add or remove lines for more or fewer people. Don't put your real numbers in GitHub; this repository is public.

The numbers aren't written into the page itself, but the site has to give them to a friend's phone to start the text, so anyone visiting the site could find them.

## The fridge

A **What's in the fridge?** button under the status opens a list of the drinks in the mini fridge. Each drink shows **Plenty** (4 or more), **Running low** (1–3) or **Out**, and the list says when it was last checked. Counts that Claude had to estimate show as "about 13".

### Setting it up

1. Get an API key at [console.anthropic.com](https://console.anthropic.com) (Settings → API Keys) and add a few dollars of credit. Each photo costs a few cents or less.
2. In `hottub-settings.php`, replace `paste-your-anthropic-api-key-here` with the key.
3. Replace `change-me-too` with a second password. Only the fridge camera uses it, so it never needs your admin password.

Never commit the real key or passwords to GitHub; this repository is public. Change them only in `hottub-settings.php` on Bluehost.

### Updating the list

Unlock with the 🔒, then open **What's in the fridge?**. Under **Fridge admin**:

- **Count from photo:** take or choose a photo of the open fridge. Claude counts the drinks (20–60 seconds) and the list updates.
- **Edit:** fix counts with − and +, add or remove drinks, and edit **Drinks you usually stock**. Put one drink per line, with a description after a dash, e.g. `Gatorade Glacier Freeze - blue bottles, stored bottoms out`. Claude uses this list to name what it sees, even when labels are hidden. Drinks on this list that Claude can't find show as **Out**.

The list is saved to `fridge.json` next to `index.php`. Photos aren't kept.

### For the fridge camera

The camera sends a photo the same way:

```sh
curl -F photo=@fridge.jpg -F key=YOUR-CAMERA-PASSWORD "https://ismikeshottubready.com/?api=fridge-photo"
```

## Troubleshooting

- **Switch flips back after reload:** the folder isn't writable by PHP. In File Manager, set the folder's permissions to `755`.
- **"Settings file not found":** `hottub-settings.php` isn't in your home folder, or is named differently. It goes in the folder that contains `public_html`.
- **Password never works:** make sure you replaced `change-me` in `hottub-settings.php` (that one is always rejected).
- **"Add your Anthropic API key" or "API key was rejected":** check `hottub-settings.php` has your whole key on its own line.
- **Count from photo takes a long time:** that's normal; Claude can take up to a minute.
- **Blank page:** the file was only partly copied, or a line in `hottub-settings.php` other than a placeholder was changed. Re-upload `index.php`, and in the settings file only replace the placeholder lines.

## Try it locally

```sh
cp settings.example.php hottub-settings.php   # then fill it in
php -S localhost:8000 -t public
```
