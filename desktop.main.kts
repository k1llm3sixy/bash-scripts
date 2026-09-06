#!/usr/bin/env kotlin

import java.io.File
import kotlin.system.exitProcess

val path = File(
    System.getProperty("user.home"),
    ".local/share/applications"
)

val text = """
    [Desktop Entry]
    Type=Application
    Name=%s
    Exec=%s
    Icon=%s
    Terminal=false
""".trimIndent()

print("\u001B[0;34mВведи название: ")
val nameInput = readln()
val name = nameInput.lowercase().replace(
    " ",
    ""
)

print("\u001B[0;34mВведи Exec: ")
val execInput = readln()

print("\u001B[0;34mВведи Icon: ")
val iconInput = readln()
checkIconPath()

val desktopFile = File(
    path,
    "$name.desktop"
)

createFile()

fun checkIconPath()
{
    if (!File(iconInput).exists())
    {
        System.err.println("\u001B[0;31mIcon файл не найден!")
        exitProcess(1)
    }
}

fun createFile()
{
    if (!desktopFile.exists())
    {
        desktopFile.createNewFile()
        writeFile()
    }
    else
    {
        System.err.println("\u001B[0;31mФайл уже существует!")
        println(desktopFile.bufferedReader().use { it.readText() })
        exitProcess(1)
    }
}

fun writeFile()
{
    desktopFile.bufferedWriter().use {
        it.write(
            text.format(
                nameInput,
                execInput,
                iconInput
            )
        )
    }
}


