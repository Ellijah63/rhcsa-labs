The fcontext labeling was difficult when it came to applying the httpd_sys_content_t to both the directory and file.
Syntax incorrect usage led me down a hole which eventually made it impossible to apply any addition custom fcontext types.
I wasn't even able to modify are add context types for index.html anymore and restorecon wasn't usable in a way.
I learned that there is a custom database using sudo semanage fcontext -l -C which shows all custom context.
There i saw all my incorrect inputs.
I used semanage fcontext -D to delete them all.
After, the correct syntax was sudo semanage fcontext -a -t httpd_sys_content_t "/srv/web8088(/.*)?"
then, sudo restorecon -Rv /srv/web8088
I originally used sudo semanage fcontext -a -t httpd_sys_content_t "/srv/web8088/(./)?"

Overall:
Ensure proper syntax, semanage fcontext -l gives examples
