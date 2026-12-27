const searchInput=document.getElementById("searchInput");
const cards=[...document.querySelectorAll(".experience-card")];
const emptyState=document.getElementById("emptyState");
let activeCategory="All";
function filterCards(){const term=(searchInput?.value||"").trim().toLowerCase();let visible=0;cards.forEach(card=>{const matchesName=card.dataset.name.toLowerCase().includes(term);const matchesCategory=activeCategory==="All"||card.dataset.category===activeCategory;const show=matchesName&&matchesCategory;card.hidden=!show;if(show)visible++});emptyState.hidden=visible!==0}
searchInput?.addEventListener("input",filterCards);
document.querySelectorAll("[data-category]").forEach(button=>button.addEventListener("click",()=>{activeCategory=button.dataset.category;document.querySelectorAll(".chip").forEach(chip=>chip.classList.toggle("selected",chip===button));filterCards()}));
const backdrop=document.getElementById("modalBackdrop");
const title=document.getElementById("modalTitle");
const message=document.getElementById("modalText");
function openNotice(heading,body){title.textContent=heading;message.textContent=body;backdrop.hidden=false}
function closeNotice(){backdrop.hidden=true}
document.getElementById("loginButton")?.addEventListener("click",()=>openNotice("Log in","Account services are not connected yet. Login and registration will be added with the backend."));
document.getElementById("signupButton")?.addEventListener("click",()=>openNotice("Join Project J","Registration is planned. This preview does not collect or store account information."));
document.getElementById("mobileProfile")?.addEventListener("click",()=>openNotice("Your profile","Profiles will become available after the account system is connected."));
document.getElementById("closeModal")?.addEventListener("click",closeNotice);
document.getElementById("modalOk")?.addEventListener("click",closeNotice);
backdrop?.addEventListener("click",event=>{if(event.target===backdrop)closeNotice()});
document.addEventListener("keydown",event=>{if(event.key==="Escape")closeNotice()});
function showView(view){const labels={discover:"Discover",market:"Marketplace",create:"Creator tools"};if(view==="discover"){document.getElementById("experiences").scrollIntoView({behavior:"smooth"});return}openNotice(labels[view]||"Project J",view==="market"?"The marketplace will include original community-created avatar items and experiences.":"Creator tools are planned for a later development milestone.");document.querySelectorAll("[data-view]").forEach(el=>el.classList.toggle("active",el.dataset.view===view))}
document.querySelectorAll("[data-view]").forEach(button=>button.addEventListener("click",()=>showView(button.dataset.view)));
document.getElementById("exploreButton")?.addEventListener("click",()=>document.getElementById("experiences").scrollIntoView({behavior:"smooth"}));
