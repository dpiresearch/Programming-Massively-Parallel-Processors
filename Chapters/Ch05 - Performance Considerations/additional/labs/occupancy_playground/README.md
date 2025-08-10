## Occupancy Playground

Learning objectives:
- Explore how threads per block and dynamic shared memory usage affect occupancy and scheduling.
- Print device properties to guide “sane defaults.”

Difficulty: Easy–Medium

Build:
- make

Run:
- ./occupancy_playground &lt;blocks&gt; &lt;threads&gt; &lt;iters&gt; &lt;shmem_bytes&gt;

Examples:
- ./occupancy_playground 128 256 1000 0
- ./occupancy_playground 128 512 1000 32768
