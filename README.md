# native-leak-profiling

A simple repository where I make random docker images that make native memory leaks more bearable to debug in Java applications.

> [!TIP]
> I'd also recommend using this image in general (leak or not) - it's known to improve performance and, in some cases, slow down or fix memory leaks.

These docker images are mainly intended for Minecraft servers, for use in Pterodactyl installations.\
These images use Jemalloc to create small heapdumps and converts them into readable GIFs (via jeprof).

You can read more about native memory leaks, how to debug them, and how to read Jeprof GIFs [here](https://github.com/jeffgriffith/native-jvm-leaks/blob/master/README.md).

> [!NOTE]
> GraalVM 24 was the last release that contains its experimental JIT optimizations, see [Detaching GraalVM from the Java Ecosystem Train](https://blogs.oracle.com/java/detaching-graalvm-from-the-java-ecosystem-train) for more information.

## Images

I'd start out with these images - they're based on the Jemalloc memory allocator, which is by far the most mature in regards to stability and how long it has been around for. If you're feeling _spicy_, check out the performance and tcmalloc images.

- Eclipse Adoptium: `ghcr.io/skullians/native-leak-profiling:java_REPLACEME` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- Eclipse Adoptium (Noble): `ghcr.io/skullians/native-leak-profiling:java_REPLACEME_noble` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- GraalVM: `ghcr.io/skullians/native-leak-profiling:java_REPLACEME_graalvm` (Supported: 25, 24, 21, 17, 11).
- Azul OpenJDK: `ghcr.io/skullians/native-leak-profiling:java_REPLACEME_zulu` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- Amazon Corretto (Debian) `ghcr.io/skullians/native-leak-profiling:java_REPLACEME_corretto` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)

GraalVM and EOL Java vers (24, 26) are excluded, since they no longer get updates.

> [!CAUTION]
> The GraalVM images are no longer maintained. GraalVM Community stopped updating them, so they will not get fixes for Java vulns... such as [Java4Shell (CVE-2026-114938)](https://www.aikido.dev/blog/java-17-rce-vulnerability-cve-2026-114938). Use Adoptium, Azul, or Corretto images instead.\
> Update, apparently they pushed a patch a week ago which is quite miraculous, but STILL don't be dumb!

# Performance Images

> [!WARNING]
> These are experimental images.\
> These use Microsoft's [Mimalloc](https://github.com/microsoft/mimalloc) allocator, an alloactor that outperforms Jemalloc, but does not have its profiling capabilities.

- Eclipse Adoptium: `ghcr.io/skullians/native-leak-profiling:java_perf_REPLACEME` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- Eclipse Adoptium (Noble): `ghcr.io/skullians/native-leak-profiling:java_perf_REPLACEME_noble` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- GraalVM: `ghcr.io/skullians/native-leak-profiling:java_perf_REPLACEME_graalvm` (Supported: 25, 24, 21, 17, 11).
- Azul OpenJDK: `ghcr.io/skullians/native-leak-profiling:java_perf_REPLACEME_zulu` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- Amazon Corretto (Debian) `ghcr.io/skullians/native-leak-profiling:java_perf_REPLACEME_corretto` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)

# TCMalloc

These are new images that I added for the hell of it. TCMalloc has shown in benchmarks that it is better than Jemalloc / Mimalloc / the traditional allocators in some applications... but Minecraft sure as hell isn't one of those things (yes, these images are typically used on minecraft-related applications if you're new to this). If you've got some reliable benchmarks, please feel free to PR in the benchmark results!

- Eclipse Adoptium: `ghcr.io/skullians/native-leak-profiling:java_tcmalloc_REPLACEME` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)
- Azul OpenJDK: `ghcr.io/skullians/native-leak-profiling:java_tcmalloc_REPLACEME_zulu` (Supported: 27, 26, 25, 24, 21, 17, 11, 8)

TCMalloc is built from the latest gperftools release (Debian's `google-perftools` package was stuck on 2.10), and runs with its own defaults.

## TCMalloc thread cache size

All of TCMalloc's per-thread caches share one budget, which defaults to 32 MiB. A JVM runs a lot of threads (GC, JIT, Netty, plugins), so if many of them allocate at once, you can raise it:

- `-Dtcmalloc_thread_cache=268435456` (in bytes) in your startup flags, or
- the `TCMALLOC_MAX_TOTAL_THREAD_CACHE_BYTES` environment variable (for example as a container variable). If both are set, the `-D` flag wins.

For reference, in a synthetic 64 thread malloc/free benchmark (Zulu 27 and Temurin 27, not a real server), the default budget gave 0.12-0.13x glibc's throughput, and 256 MiB gave 1.4-1.5x. A bigger budget uses more memory, though, and TCMalloc keeps freed memory instead of returning it to the OS, so expect a much higher RSS than with glibc or Jemalloc either way.

## Usage

### Automatic Jemalloc/Jeprof dumps

Once you have set the custom docker image, add the `-Ddump=true` JVM flag, and let the server run and allow Jeprof GIFs to accumulate in `dumps/output`.\
By default, Jemalloc is configured to make dumps every 2GiB of memory allocation - these dumps will not freeze your server, and they are only 50-200KiB in size.\
However, the Docker images will automatically remove these and convert them into readable GIFs, each of which are around 200-300KiB. Plan accordingly for increased storage usage if you plan to run it for a long time.\
You can then analyze these GIFs once created - you will have a lot to go through - (see https://github.com/jeffgriffith/native-jvm-leaks/blob/master/README.md)

### Thread Dumping

This docker image also automatically takes and analyzes thread dumps for certain keywords.\
You must enable this with the `-Danalyse=true` flag.\
You must also specify the following flags:

- `-Dinterval=60` - This is the interval in seconds that thread dumps will be taken. Realistically, the lower the better, as you have a better chance of taking a thread dump when the native method is being called from the JVM.
- `-Dkeyword=keyword` - This is the keyword that should be checked for in the thread dump. \*\*If this matches, the thread dump will be copied to `dumps/traces`.

Don't get me wrong - this isn't as easy as it sounds - these Jemalloc dumps and Jeprof GIFs **will not tell you what is causing the native leak directly**. For example, we had a chat plugin that didn't close zip inflators, which caused our leak. We only knew it was this plugin when we removed the plugin.\
Chances are, you'll have to do something similar, which may prove difficult - ideally try to check src core of plugins / mods, although this may prove difficult for paid resources.

### Key points for reading generated GIFs

- Data points that link to `je_malloc_default` **without** passing through `os#malloc` will likely be a native memory leak. These data points do not pass directly through the JVM collector thus cannot be GC'd.

### Other Notes

You can also use this docker image for the improved performance of Jemalloc itself. Disable with `-Djemalloc=false` flag - by default, all profiling tools are disabled.

For performance images, use `-Dmimalloc=false`. For TCMalloc images, use `-Dtcmalloc=false`.

## Why?

I started working on a Jemalloc native memory profiling image once encountered significant native memory leaks on our Velocity proxy.

At some points we were hitting 40gb off-heap usage.

As a result, we had to move out of Pterodactyl + Docker, and run our proxies in SSH temporarily with Jemalloc enabled to profile the leak...
This is because you must supply jeprof with the java binary used to make the dumps, so people can't SSH in manually and run jeprof there, otherwise you get an output GIF that is a garbled mess.

In our case, it was a native leak as a result of ZIP inflators not being AutoCloseable - one of our plugins made use of these for regular plugin messages, resulting in a very quick native leak.

I wanted to plan for the future, in case I experienced a similar issue, thus here we are.

## Acknowledgements

- These are adapted Dockerfiles and entrypoints from [pterodactyl/yolks](https://github.com/pterodactyl/yolks/tree/master/java).
- Meta's continuation of the original Jemalloc project - https://github.com/facebook/jemalloc
