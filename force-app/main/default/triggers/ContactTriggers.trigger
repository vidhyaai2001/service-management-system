trigger ContactTriggers on Contact (after insert) {
    
  RecursionHandling.recursiveCallHandling(trigger.new);
    
}