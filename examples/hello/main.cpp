// The smallest rMlib app: a line of text, centred, until AppLoad closes it
#include <UI.h>

using namespace rmlib;

int
main() {
  unistdpp::fatalOnError(runApp(Center(Text("Hello from rMlib", 64))));
  return 0;
}
