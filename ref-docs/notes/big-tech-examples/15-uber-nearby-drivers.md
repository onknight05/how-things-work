# 15. How Uber Finds Nearby Drivers

**Source:** [How Uber Finds Nearby Drivers at 1 Million Requests per Second](https://newsletter.systemdesign.one/p/how-does-uber-find-nearby-drivers) - Neo Kim, #31, Jan 2024
**Coverage:** Free preview. Covers location indexing (in depth) and location storage. Cuts off at "3. Scalability".

Supplemented with the condensed version in the **System Design Playbook** PDF (page 15), which the newsletter gives away on signup.

## 1. Location indexing: H3

Finding nearby drivers from raw lat/long does not work at scale, so locations are indexed.

**H3** is Uber's own hexagonal hierarchical geospatial indexing system. It divides Earth's surface into cells on a flat grid, each with a unique **64-bit integer** ID. An H3 index is a reference to a specific cell.

The query: identify the cells covering the rider's area, list the drivers in those cells, sort by **ETA**.

H3 combines two properties, and each is chosen for a reason.

### i) Hierarchical indexing

You need very high resolution to find drivers accurately, but small cells mean high storage cost, and large cells hide detail.

So: a **hierarchical grid** where smaller hexagons are subdivisions of bigger hexagons.
- Enables **data compression**: low-detail areas use few cells, high-detail areas use many
- Changing resolution is easy because a child cell's identifier can be **truncated** to get its ancestor

Implementation details:
- The global grid has **122 base cells**
- **12 of the 122 are pentagons**, because you cannot tile a sphere with hexagons alone. H3 treats a pentagon as a hexagon with a part missing.
- Hexagons do not subdivide perfectly, so each hexagon is subdivided into **7 hexagons with a known amount of error**, and children are rotated to fit the parent's shape
- **16 resolution levels**, indexing areas as small as **1 square meter**
- The cell identifier is the **sharding key** for partitioning

### ii) Why hexagons

You can grid with triangles, squares, or hexagons. Hexagons win on distance measurement: **every neighboring cell is the same distance from the center cell**.

With squares, some neighbors share an edge and others share a vertex - two different distances. With triangles, three. Distance measurement in those grids needs extra coefficients. Hexagons make it uniform.

### iii) Hierarchical algorithms

- **Indexing function**: takes lat, long, resolution -> returns the cell identifier
- **kRing function**: finds the neighboring cells around a cell
- **Constant-time bitwise operations** to truncate the index, so switching resolution is O(1)

## 2. Location storage

Driver apps send location every few seconds, but GPS signals are noisy and sparse on poor networks. Accurate location is essential, so they do **map matching** - transforming raw GPS signals into actual road segments.

Storage layout:
- **Apache Cassandra** stores raw locations for long-term durability. Cassandra is optimized for writes.
- **Redis** sits on top to shed reads. It stores recent per-driver locations and **buffers enough data points to perform map matching**.
- Map-matched data is written back to a **separate Cassandra schema**.

So Redis is not just a cache here - it is the working buffer that map matching operates over.

## Behind the paywall

Section 3, Scalability. The playbook version adds one detail: they use a **consistent hash ring** for scalability alongside the H3 sharding.

## From the System Design Playbook (condensed version)

1. Created H3, a hexagonal hierarchical geospatial index
2. Find nearby drivers by indexing locations with H3
3. Divide Earth into cells on a flat grid, use the rider's nearby cells to find drivers
4. Hexagonal cells because distance between cells is easier to measure
5. Subdivide each hexagon into 7 hexagons for multiple resolutions
6. Bitwise operations to switch resolution in constant time
7. Index areas as small as 1 square meter, consistent hash ring for scalability

## Compare with Tinder (note 13)

Tinder solves the same problem with Google's **S2** (square cells, Hilbert curve). Both are hierarchical 64-bit-ID space-filling-curve indexes used simultaneously as a proximity index and a shard key. The hexagon-vs-square choice comes down to how much uniform distance measurement matters: Uber sorts by ETA, so it matters a lot.

## Takeaways

1. Proximity search at scale is always the same shape: map 2D coordinates to a 1D hierarchical cell ID, then use that ID as both index and shard key.
2. Hexagons give uniform neighbor distance. That is the entire argument for H3 over a square grid.
3. Truncate the ID to change resolution. Hierarchical encoding turns a zoom operation into a bit shift.
4. Raw GPS is not usable data. Map matching to road segments is a required preprocessing step, and the buffer it needs shapes the storage design.
5. Cassandra for durable writes + Redis for reads and buffering is a recurring pairing for high-frequency telemetry.
