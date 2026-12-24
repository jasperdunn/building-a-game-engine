# Building a Game Engine

Learning 3D graphics with Zig, SDL3, and Slang

> [!NOTE]
> Here you'll find the source code for each article within my [Building a Game Engine](https://www.jasperdunn.com/series/building-a-game-engine/) series.
>
> You'll need to have [Zig installed](#installing-zig) to follow along.

## Running the code

Each article has a folder with this name: `<number>-<url-slug>`.

Inside it there are two folders:

- `begin` holds the code that the article starts with. Work in here as you follow along.
- `end` holds the finished code.

First, build all the articles from the root of the repository:

```sh
zig build
```

Then run the project that you're working on:

```sh
zig build 003-the-square-moves-faster-on-my-machine/begin
```

> [!NOTE]
> "Zig, SDL3, and a window" only has an `end` folder, because you learn how to create the project yourself.

## Articles

|     | Article                                                                                                         | Begin                                                                                                | End                                                                                              |
| --- | --------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| 1   | [The other side of the screen](https://www.jasperdunn.com/blog/the-other-side-of-the-screen/)                   | —                                                                                                    | —                                                                                                |
| 2   | [Zig, SDL3, and a window](https://www.jasperdunn.com/blog/zig-sdl3-and-a-window/)                               | —                                                                                                    | [`002-zig-sdl3-and-a-window/end`](002-zig-sdl3-and-a-window/end)                                 |
| 3   | [The square moves faster on my machine](https://www.jasperdunn.com/blog/the-square-moves-faster-on-my-machine/) | [`003-the-square-moves-faster-on-my-machine/begin`](003-the-square-moves-faster-on-my-machine/begin) | [`003-the-square-moves-faster-on-my-machine/end`](003-the-square-moves-faster-on-my-machine/end) |
| 4   | [Lost in space](https://www.jasperdunn.com/blog/lost-in-space/)                                                 | [`004-lost-in-space/begin`](004-lost-in-space/begin)                                                 | [`004-lost-in-space/end`](004-lost-in-space/end)                                                 |
| 5   | [Points of view](https://www.jasperdunn.com/blog/points-of-view/)                                               | [`005-points-of-view/begin`](005-points-of-view/begin)                                               | [`005-points-of-view/end`](005-points-of-view/end)                                               |
| 6   | [The way the cube spins](https://www.jasperdunn.com/blog/the-way-the-cube-spins/)                               | [`006-the-way-the-cube-spins/begin`](006-the-way-the-cube-spins/begin)                               | [`006-the-way-the-cube-spins/end`](006-the-way-the-cube-spins/end)                               |
| 7   | [Back in shape](https://www.jasperdunn.com/blog/back-in-shape/)                                                 | [`007-back-in-shape/begin`](007-back-in-shape/begin)                                                 | [`007-back-in-shape/end`](007-back-in-shape/end)                                                 |

## Installing Zig

If you're using Visual Studio Code like me, the best way to install Zig is with the [official extension](https://marketplace.visualstudio.com/items?itemName=ziglang.vscode-zig) (which includes ZLS). We're using `0.16.0` at the time of writing.

You can find the VS Code settings I'm using in [Zig, SDL3, and a window](https://www.jasperdunn.com/blog/zig-sdl3-and-a-window/#installing-zig).

Alternatively you can [install Zig directly](https://ziglang.org/learn/getting-started/#direct) or via [package managers](https://ziglang.org/learn/getting-started/#managers). You'll also want to install [ZLS (Zig Language Server)](https://zigtools.org/zls/install/).

## Tab completion

Zig has [shell completions](https://github.com/ziglang/shell-completions), so you can type `zig build 003` and press Tab to complete the name of the article's folder. Then type `b` or `e` and press Tab again to choose `begin` or `end`.

To install them, follow the steps for your shell in the [shell completions README](https://github.com/ziglang/shell-completions#readme).

If you use [Oh My Zsh](https://ohmyz.sh/), you can do this instead:

1. Clone the plugin:

   ```sh
   git clone https://github.com/ziglang/shell-completions ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zig-shell-completions
   ```

2. Enable it:

   ```sh
   omz plugin enable zig-shell-completions
   ```
