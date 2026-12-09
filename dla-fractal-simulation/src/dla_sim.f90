program plot_cluster
    implicit none
    
    logical :: grid(801, 801)
    integer :: x, y, seed_x, seed_y, n, i, target_particles
    real :: c, angle, pi, r_start, r_kill, dist, r_max
    logical :: stuck, walk_aborted
    
    integer :: x_list(5000), y_list(5000)
    
    integer :: steps, failed_launches
    integer, parameter :: max_steps = 50000
    integer, parameter :: max_failures = 100000
    
    pi = 3.14159265
    target_particles = 5000
    
    ! Initialize true random seed using OS entropy
    call random_seed()
    
    ! Setup 801x801 grid with the seed perfectly centered
    grid = .false.
    seed_x = 401
    seed_y = 401
    grid(seed_x, seed_y) = .true.
    r_max = 0.0 
    
    x_list(1) = seed_x
    y_list(1) = seed_y
    
    print *, "Growing cluster to ", target_particles, " particles..."
    
    do n = 2, target_particles
        stuck = .false.
        failed_launches = 0
        
        do while (.not. stuck)
            ! Dynamic boundaries optimized for physical accuracy and computation time
            r_start = r_max + 5.0
            r_kill  = r_max + 50.0
            
            call random_number(c)
            angle = c * 2.0 * pi
            x = seed_x + nint(r_start * cos(angle))
            y = seed_y + nint(r_start * sin(angle))
            
            steps = 0
            walk_aborted = .false.
            
            do while (.not. stuck .and. .not. walk_aborted)
                steps = steps + 1
                
                ! Circuit breaker: Stop infinite inner loops
                if (steps > max_steps) then
                    walk_aborted = .true.
                    exit
                end if
                
                ! 2D Lattice Random Walk
                call random_number(c)
                if (c < 0.25) then
                    x = x + 1
                else if (c >= 0.25 .and. c < 0.5) then
                    x = x - 1
                else if (c >= 0.5 .and. c < 0.75) then
                    y = y + 1
                else
                    y = y - 1
                end if
                
                ! Boundary guard: Prevent array out-of-bounds crashes
                if (x <= 2 .or. x >= 800 .or. y <= 2 .or. y >= 800) then
                    walk_aborted = .true.
                    exit
                end if
                
                dist = sqrt(real((x - seed_x)**2 + (y - seed_y)**2))
                
                ! Boundary limit: Kill walker if it wanders too far
                if (dist > r_kill) then
                    walk_aborted = .true.
                    exit 
                    
                ! Topological impossibility defense: Abort if on occupied site
                else if (grid(x, y)) then
                    walk_aborted = .true.
                    exit
                    
                ! Sticking condition: Adjacent to the cluster
                else if (grid(x+1, y) .or. grid(x-1, y) .or. grid(x, y+1) .or. grid(x, y-1)) then
                    grid(x, y) = .true.
                    stuck = .true.
                    
                    x_list(n) = x
                    y_list(n) = y
                    
                    if (dist > r_max) r_max = dist
                end if
            end do
            
            ! Circuit breaker: Outer loop fail-safe
            if (walk_aborted) then
                failed_launches = failed_launches + 1
                if (failed_launches > max_failures) then
                    print *, "FATAL: Too many lost walkers at particle ", n
                    print *, "Saving partial data before exit..."
                    
                    open(unit=10, file='cluster_partial.csv', status='replace')
                    write(10, '(A)') 'X,Y'
                    do i = 1, n - 1
                        write(10, '(I0, ",", I0)') x_list(i), y_list(i)
                    end do
                    close(10)
                    
                    error stop "Simulation aborted due to trapped walker."
                end if
            end if
            
        end do
        
        if (mod(n, 1000) == 0) print *, n, " particles attached..."
    end do
    
    print *, "Exporting coordinates..."
    open(unit=10, file='cluster.csv', status='replace')
    write(10, '(A)') 'X,Y'
    do n = 1, target_particles
        write(10, '(I0, ",", I0)') x_list(n), y_list(n)
    end do
    close(10)
    
    print *, "Simulation Complete."

end program plot_cluster