use std::{fs::File,io::{BufReader,BufWriter}};
fn main(){let a:Vec<String>=std::env::args().collect();
 let d=rbx_xml::from_reader(BufReader::new(File::open(&a[1]).unwrap()),rbx_xml::DecodeOptions::new().property_behavior(rbx_xml::DecodePropertyBehavior::ErrorOnUnknown)).unwrap();
 let mut c=std::collections::BTreeMap::new();for i in d.descendants(){*c.entry(i.class.to_string()).or_insert(0)+=1;}println!("{:?}",c);
 rbx_binary::to_writer(BufWriter::new(File::create(&a[2]).unwrap()),&d,d.root().children()).unwrap();
 let e=rbx_binary::from_reader(BufReader::new(File::open(&a[2]).unwrap())).unwrap();println!("binario {}",e.descendants().count());
 for i in e.descendants(){if i.class.as_str()=="Humanoid"||i.name=="Left Shoulder"||i.name=="Lava"||i.class.as_str()=="Fire"||i.name=="face"||i.class.as_str()=="Workspace"{let mut v:Vec<_>=i.properties.iter().map(|(k,v)|format!("{k}={v:?}")).collect();v.sort();println!("{} {}: {}",i.class,i.name,v.join("; ").chars().take(900).collect::<String>());if i.name=="Lava"{break}}}
}
