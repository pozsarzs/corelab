# CoreLAB

**Modular Processor Simulation Framework**

Copyright (C) 2026 Pozsár Zsolt <pozsarzs@gmail.com>

## Building and installing from the source package

This document describes how to build CoreLAB from the source package on
Unix-like systems and Windows.

## Unix-like systems

### Configuration

Run the `configure` script from the source directory:

```sh
./configure [app=no] [lib=no] [lhelp=no] [stagedir=...]
```

All options are optional. Use only the options needed for your build.

|Option        |Description                                    |
|--------------|-----------------------------------------------|
|`app=no`      |Disable compilation of the main application.   |
|`lib=no`      |Disable compilation of plugins.                |
|`lhelp=no`    |Disable compilation of LHelp.                  |
|`stagedir=...`|Install files into a FreeBSD staging directory.|

The `stagedir` option is intended for staging a package build. Replace `...`
with the path to the staging directory.

### Build

Compile the program:

```sh
make
```

### Install

Install the program:

```sh
make install
```

The command may require elevated privileges, depending on the installation
destination and your system configuration.

### Uninstall

Remove the installed program:

```sh
make uninstall
```

### Additional target

Create the CHM help file:

```sh
make createhelp
```

## Windows

CoreLAB can be built for both 32-bit and 64-bit Windows.

### Requirements

The following tools and components are required:

- Free Pascal Compiler (FPC) for the target architecture.
- Lazarus and its LCL components.
- GNU Make.

The Free Pascal `bin` directory must be included in the system `PATH`. It
contains the compiler and additional build tools, including `make` and
`rstconv`.

The Windows Makefiles expect the Lazarus LCL directory at
`C:\\lazarus\\lcl`. If Lazarus is installed elsewhere, update the `lcldir`
setting in the corresponding Makefile.

### Build

Open a command prompt and change to the source directory:

```bat
cd source
```

For 32-bit Windows, run:

```bat
buildw32.bat [/noapp] [/nolib] [/nolhelp]
```

For 64-bit Windows, run:

```bat
buildw64.bat [/noapp] [/nolib] [/nolhelp]
```

The available options are the same for both build scripts:

|Option    |Description                                  |
|----------|---------------------------------------------|
|`/?`      |Display the build script's usage information.|
|`/noapp`  |Skip compilation of the main application.    |
|`/nolib`  |Skip compilation of plugins.                 |
|`/nolhelp`|Skip compilation of LHelp.                   |

### Target architecture

The 32-bit and 64-bit builds use separate Makefiles. Their target settings
are:

|Setting       |32-bit Windows|64-bit Windows|
|--------------|--------------|--------------|
|`architecture`|`i386`        | `x86_64`     |
|`os`          |`win32`       | `win64`      |
|`fpc`         |`ppc386`      | `ppcx64`     |

The remaining Makefile settings are shared by the two targets.

The build scripts invoke the corresponding Makefiles automatically.
