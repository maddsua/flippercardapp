# flippercardapp - No-nonsense self-hostable flash card app

Finally, a flashcard app that doesn’t waste your time with a bunch of nonsense features locked behind a premium subscription that requires your personal data to access.

In other words, this app lets you create and share interactive flashcards which… shocker - look like actual cards! Completely free of charge, no ads, self-hostable and sovereign by design.

## User story

As a user all you need is a link to a quiz, collection or just the app itself. After that you can freely click around and explore available content.

### Screenshots:

<table>
	<tr>
		<td>Quiz with 3 answer options</td>
		<td>Picking a wrong answer</td>
		<td>Card flips and shows the correct one</td>
	</tr>
	<tr>
		<td><img src="docs/screenshots/screenshot_quiz_1.png" width="410" /></td>
		<td><img src="docs/screenshots/screenshot_quiz_2.png" width="410" /></td>
		<td><img src="docs/screenshots/screenshot_quiz_3.png" width="410" /></td>
	</tr>
 </table>

<table>
	<tr>
		<td>Picking the right answer</td>
		<td>Finishing a deck</td>
		<td>Cards and collections can by found by topics and keywords</td>
	</tr>
	<tr>
		<td><img src="docs/screenshots/screenshot_quiz_4.png" width="410" /></td>
		<td><img src="docs/screenshots/screenshot_quiz_5.png" width="410" /></td>
		<td><img src="docs/screenshots/screenshot_search_1.png" width="410" /></td>
	</tr>
</table>

## Editors perspective

To become an editor you must either have root user's credentials or to be invided by someone with admin privileges.

That grants you RW access to card decks (quizes) and collections.

Each collection consists of multiple card decks, which in turn contain multiple cards.

Cards can contain formatted text, images and answer options. Usually, the front face contains a question with the answer being hidden on the other side of a card. Clicking wrong answer options will cause a card to flip and reveal the correct answer. Users can flip cards manually if they wish so.

#### Text formatting

Text formatting is done by wrapping a block of text into double curly braces followed by a pipe and a list of piped modifiers. See example:

```jsx
{{ selected text | bold | underline | fill-var(--app-theme-spooky-orange) | text-white | size-l }}
```

List of all modifiers:

- `bold`: Makes text bold
- `strikethrough`: Draws a line through the text
- `underline`: Draws a line under the text
- `text-[color]`: Changes text color. Colors might be a raw css color value, RGB hex or a css variable reference.  Example: `text-black`
- `fill-[color]`: Changes the color behind text (highlihting). Colors might be a raw css color value, RGB hex or a css variable reference. Example: `fill-yellow`
- `size-[size]`: Changes text size. Sizes include: 'xs', 's', 'm', 'l' and 'xl'. Example: `size-xl`

List of defined app theme colors:

- ![--app-theme-carbon](https://via.placeholder.com/15/2B2B2B/000000?text=+) `--app-theme-carbon`
- ![--app-theme-midnight](https://via.placeholder.com/15/18202d/000000?text=+) `--app-theme-midnight`
- ![--app-theme-midnight-glow](https://via.placeholder.com/15/2f3c4e/000000?text=+) `--app-theme-midnight-glow`
- ![--app-theme-bishop](https://via.placeholder.com/15/D72600/000000?text=+) `--app-theme-bishop`
- ![--app-theme-sapphire](https://via.placeholder.com/15/0956BF/000000?text=+) `--app-theme-sapphire`
- ![--app-theme-rich-mint](https://via.placeholder.com/15/379711/000000?text=+) `--app-theme-rich-mint`
- ![--app-theme-sapphire](https://via.placeholder.com/15/0956BF/000000?text=+) `--app-theme-sapphire`
- ![--app-theme-sporty-yellow](https://via.placeholder.com/15/ECD407/000000?text=+) `--app-theme-sporty-yellow`
- ![--app-theme-sky-blue](https://via.placeholder.com/15/464ee8/000000?text=+) `--app-theme-sky-blue`
- ![--app-theme-deep-lavender](https://via.placeholder.com/15/7b82f9/000000?text=+) `--app-theme-deep-lavender`
- ![--app-theme-spooky-orange](https://via.placeholder.com/15/e79600/000000?text=+) `--app-theme-spooky-orange`
- ![--app-theme-blood-red](https://via.placeholder.com/15/ff2200/000000?text=+) `--app-theme-blood-red`
- ![--app-theme-irish-green](https://via.placeholder.com/15/00c656/000000?text=+) `--app-theme-irish-green`
- ![--app-theme-malachite](https://via.placeholder.com/15/00AB73/000000?text=+) `--app-theme-malachite`
- ![--app-theme-tangerine](https://via.placeholder.com/15/DC5922/000000?text=+) `--app-theme-tangerine`
- ![--app-theme-electric-violet](https://via.placeholder.com/15/6E24D5/000000?text=+) `--app-theme-electric-violet`
- ![--app-theme-fuchsia-rose](https://via.placeholder.com/15/c11560/000000?text=+) `--app-theme-fuchsia-rose`
- ![--app-theme-cobalt](https://via.placeholder.com/15/086BCE/000000?text=+) `--app-theme-cobalt`

## Deployment shenanigans

Actually deploying the app is probably simpler than downloading one from the AppStore.

### Retrieving a docker image

Head to [Releases](https://github.com/maddsua/flippercardapp/pkgs/container/flippercardapp) and grab the latest release docker image there.

### Spinning up a container
Create a container using the image from the previous step. Attach a persistent volume to /app/data as container are ephemeral in their nature and require volumes to preserve app’s content.

Configure container’s environment variable using the provided options:

- `PORT`: Sets a TCP port on which the app will listen for incoming connections
- `INIT_ROOT_USERNAME`: Sets a root user’s name that’ll be created on first start
- `INIT_ROOT_PASSWORD`: Sets root user’s password. Omitting it will prompt the app to generate a new random password and to print it to the logs
- `INIT_RESET_ROOT_PASSWORD`: Forces password reset on each app startup. Used for debugging and whatnot, you probably won’t ever need to use it.
- `DATA_DIR`: Optional override for app data location path. Don’t forget to mount a volume to a specified path if you end up changing it.
- `LOG_FMT`: Sets logging format. Set it to ‘json’ to get structural logging instead of simplified human-readable lines
- `APP_DOMAIN`: Sets frontend domain name so that the backend knows how to generate preview links, etc.

### Quick demo with docker/podman

Having docker or podman installed on your system use this command to quickly spin up a demo app:

**With docker**

```sh
docker run -it --rm -e PORT=80 -p 8080:80 ghcr.io/maddsua/flippercardapp:latest
```

**With podman**
```sh
podman run -it --rm -e PORT=80 -p 8080:80 ghcr.io/maddsua/flippercardapp:latest
```

Then head to https://localhost:8080 to see the app in action.

### Starting production containers

Deploying a production-ready version isn't any more complicated, for that matter:

```sh
podman run \
	--name flippercardapp \
	--detach \
	-e PORT=80 \
	-e APP_DOMAIN=example.com \
	-e LOG_FMT=json \
	-e INIT_ROOT_USERNAME=username \
	-e INIT_ROOT_PASSWORD=asuperstrongpassword \
	-p 8080:80 \
	-v flippercardapp_data:/app/data \
	ghcr.io/maddsua/flippercardapp:latest
```

Just don't forget to change the root username and password, as well as the app's domain. It's also worth mentioning that you'd need a reverse proxy providing a TLS connection so that the app could be accessed over public networks.

---

As you can see, it is indeed a nice handy app. Have fun with it!
