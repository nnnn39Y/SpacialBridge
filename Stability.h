#import <mach/mach.h>
// Opt-in, bounded run. No samples, filenames, or device identifiers.
static void measure(NSInteger elapsed,BOOL visible,NSInteger frames,NSInteger active,NSInteger drops,NSInteger status){
 static double end,next;
 static FILE *log;
 static dispatch_once_t once;
 dispatch_once(&once,^{
  if(![NSProcessInfo.processInfo.arguments containsObject:@"--stability"])return;
  NSString *root=NSBundle.mainBundle.bundlePath.stringByDeletingLastPathComponent;
  NSString *file=[root stringByAppendingPathComponent:@"stability.csv"];
  log=fopen(file.fileSystemRepresentation,"wx");
  if(!log)return;
  fprintf(log,"unix,elapsed,visible,frames,signal_frames,drops,renderer,footprint_bytes,cpu_seconds\n");
  end=NSProcessInfo.processInfo.systemUptime+7200;
 });
 double now=NSProcessInfo.processInfo.systemUptime;
 if(!log||now<next)return;
 task_vm_info_data_t vm={0};
 mach_msg_type_number_t size=TASK_VM_INFO_COUNT;
 task_info(mach_task_self(),TASK_VM_INFO,(task_info_t)&vm,&size);
 fprintf(log,"%lld,%ld,%d,%ld,%ld,%ld,%ld,%llu,%.3f\n",(long long)time(NULL),elapsed,visible,frames,active,drops,status,(unsigned long long)vm.phys_footprint,(double)clock()/CLOCKS_PER_SEC);
 fflush(log);
 next=now+60;
 if(now>=end){fclose(log);log=NULL;}
}
