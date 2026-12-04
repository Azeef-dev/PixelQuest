#import <Foundation/Foundation.h>
#import "GameEngine.h"
#include <sys/socket.h>
#include <netinet/in.h>
#include <unistd.h>

NSString *readFile(NSString *path) {
    return [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil];
}

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        GameEngine *engine = [[GameEngine alloc] init];
        int server_fd = socket(AF_INET, SOCK_STREAM, 0);
        int opt = 1;
        setsockopt(server_fd, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

        struct sockaddr_in address;
        address.sin_family = AF_INET;
        address.sin_addr.s_addr = INADDR_ANY;
        address.sin_port = htons(8080);

        bind(server_fd, (struct sockaddr *)&address, sizeof(address));
        listen(server_fd, 10);

        NSLog(@"PixelQuest Objective-C Server running at http://localhost:8080");

        while (1) {
            int client_socket = accept(server_fd, NULL, NULL);
            if (client_socket < 0) continue;

            char buffer[4096] = {0};
            read(client_socket, buffer, sizeof(buffer) - 1);
            NSString *request = [NSString stringWithUTF8String:buffer];

            NSString *contentType = @"text/html";
            NSString *body = @"";

            if ([request hasPrefix:@"GET /style.css"]) {
                contentType = @"text/css";
                body = readFile(@"public/style.css") ?: @"";
            } else if ([request hasPrefix:@"GET /app.js"]) {
                contentType = @"application/javascript";
                body = readFile(@"public/app.js") ?: @"";
            } else if ([request hasPrefix:@"GET /api/action?name="]) {
                contentType = @"application/json";
                NSRange start = [request rangeOfString:@"name="];
                NSRange end = [request rangeOfString:@" HTTP"];
                NSString *action = @"start";
                if (start.location != NSNotFound && end.location != NSNotFound) {
                    NSUInteger loc = start.location + start.length;
                    action = [request substringWithRange:NSMakeRange(loc, end.location - loc)];
                }
                body = [engine processAction:action];
            } else {
                contentType = @"text/html";
                body = readFile(@"public/index.html") ?: @"<h1>Missing index.html</h1>";
            }

            NSData *bodyData = [body dataUsingEncoding:NSUTF8StringEncoding];
            NSString *header = [NSString stringWithFormat:
                @"HTTP/1.1 200 OK\r\nContent-Type: %@; charset=UTF-8\r\nContent-Length: %lu\r\nConnection: close\r\n\r\n",
                contentType, (unsigned long)bodyData.length];

            write(client_socket, [header UTF8String], strlen([header UTF8String]));
            write(client_socket, bodyData.bytes, bodyData.length);
            close(client_socket);
        }
    }
    return 0;
}