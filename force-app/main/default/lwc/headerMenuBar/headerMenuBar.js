import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
// import GConnect_While_logo from '@salesforce/resourceUrl/GConnect_While_logo';
import GConnectLogo from '@salesforce/resourceUrl/GconnectLogo';

import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import USER_ID from "@salesforce/user/Id";
import ORG_URL from '@salesforce/label/c.MC_Site_URL';


import getAccountAndCompanyData from '@salesforce/apex/AccountMainContractorController.getAccountAndCompanyData';
import searchAccounts from '@salesforce/apex/AccountMainContractorController.searchAccounts';
import { loadStyle } from 'lightning/platformResourceLoader';
import globalStyle from '@salesforce/resourceUrl/globalStyle';

export default class HeaderMenuBar extends NavigationMixin(LightningElement) {

    globalStyleLoaded = false;
		ORG_URL = ORG_URL;
    // @track GConnectWhileLogo = GConnect_While_logo;
    @track GConnectWhileLogo = `${GConnectLogo}/Connect-Wordmark-Whiteout.png`;

    overviewIcon = `${HEADER_ICONS}/HeaderIcons/Overview.png`;
    contractorsIcon = `${HEADER_ICONS}/HeaderIcons/Contractors.png`;
    financesIcon = `${HEADER_ICONS}/HeaderIcons/Finances.png`;
    marketplaceIcon = `${HEADER_ICONS}/HeaderIcons/Marketplace.png`;
    notificaationIcon = `${HEADER_ICONS}/HeaderIcons/Notification.png`;
    settingsIcon = `${HEADER_ICONS}/HeaderIcons/Settings.png`;
    profilePic = `${HEADER_ICONS}/HeaderIcons/DefaultProfilePic.png`;
    dashboardIcon = `${HEADER_ICONS}/HeaderIcons/Dashboard.png`;
    complianceIcon = `${HEADER_ICONS}/HeaderIcons/Compliance.png`;
    documentsIcon = `${HEADER_ICONS}/HeaderIcons/Documents.png`;
    engagedIcon = `${HEADER_ICONS}/HeaderIcons/Engaged.png`;
    trackerIcon = `${HEADER_ICONS}/HeaderIcons/Tracker.png`;
    disengagedIcon = `${HEADER_ICONS}/HeaderIcons/Disengaged.png`;
    profileSettingIcon = `${HEADER_ICONS}/HeaderIcons/ProfileSetting.png`;
    logoutIcon = `${HEADER_ICONS}/HeaderIcons/Logout.png`;

    @track menuSubMenuItems = [];
    @track subMenuList = [];
    @track subMenuAvaliable = false;

    @track activeDashboard = false;
    @track activeCompliance = false;
    @track activeDocuments = false;
    @track activeEngaged = false;
    @track activeTracker = false;
    @track activeDisengaged = false;

    @track visibleProfileDropdown = false;
    @track visibleSettingDropdown = false;
    @track visibleNewContractorModal = false;

    @track globalSearchValue;
    @track accountData = [];
    @track contactData = [];
    @track companyData = [];

    @track currentEventMenu;

    @track currentContactId;

    @track parentMenuId;
    @track subMenuId;


    @track searchValue = '';  // To track search input value
    @track accounts = [];     // To store the search results
    @track searchError;
    searchTimeout;         // To handle errors
    @track selectedAccountStatus = '';
    @track noResultsFound = false;

    @track currentAccountId;

    @wire(CurrentPageReference)
    currentPageReference;
    currentMenuItem;

    engagedContractorStatuses = ['Engaged'];
    disEngagedContractorStatuses = ['Disengaged'];

    @wire(getAccountAndCompanyData, { userId: USER_ID })
    wiredData({ error, data }) {
        if (data) {
            console.log('USER_ID-->', USER_ID);
            console.log('this.accountData-->', JSON.stringify(data));
            
            this.accountData = data.accountData;
            this.contactData = data.contactData;
            this.companyData = data.companyData;
            let profileImage = this.companyData[0].DSP_Logo__c;
            this.profilePic = profileImage;
            this.currentContactId = this.contactData[0].Id;
            this.currentAccountId =  this.contactData[0].AccountId;

        } else if (error) {
            this.accountData = [];
            this.contactData = [];
            this.companyData = [];

        }
    }


    constructor() {
        super();

        this.menuSubMenuItems = [
            {
                id: '1',
                label: 'Overview',
                iconName: this.overviewIcon,
                selected: false,
                subMenu: [
                    { id: '101', label: 'Dashboard', iconName: this.dashboardIcon, selected: false }
                    // { id: '102', label: 'Compliance', iconName: this.complianceIcon, selected: false },
                    // { id: '103', label: 'Documents', iconName: this.documentsIcon, selected: false },
                ]
            },
            {
                id: '2',
                label: 'Contractors',
                iconName: this.contractorsIcon,
                selected: false,
                subMenu: [
                    { id: '201', label: 'Engaged Contractors', iconName: this.engagedIcon, selected: false },
                    { id: '202', label: 'Onboarding Tracker', iconName: this.trackerIcon, selected: false },
                    { id: '203', label: 'Disengaged', iconName: this.disengagedIcon, selected: false },
                ]
            }
            // {
            //     id: '3',
            //     label: 'Finances',
            //     iconName: this.financesIcon,
            //     selected: false
            // },
            // {
            //     id: '4',
            //     label: 'Marketplace',
            //     iconName: this.marketplaceIcon,
            //     selected: false
            // }

        ];
    }

    connectedCallback() {
        Promise.all([
            loadStyle(this, `${globalStyle}/global.css`)
        ])
        
      .then(() => {})
      .catch(error => {
        console.error('Failed to load font CSS:', error);
      });
        
        const style = document.createElement('style');
        style.innerText = `
                    body {
                        font-size:14px !important; 
                        font-family: var(--color-font-primary) !important;
                    }

                    .cCenterPanel {
                        max-width: unset !important;
                        margin: unset !important;
                        padding: unset !important;
                    } 
                    .slds-col--padded {
                        padding: unset !important;
                    }
                    .searchBarMC .slds-button{
                        border: none; !important;
                    }
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);

        this.deactivateAllTab();

        if (this.currentPageReference.attributes.name == 'Home') {
            this.currentMenuItem = 'Dashboard';
            this.activeDashboard = true;
        }
        if (this.currentPageReference.attributes.name == 'Compliance__c') {
            this.currentMenuItem = 'Compliance';
            this.activeCompliance = true;
        }
        if (this.currentPageReference.attributes.name == 'disengaged__c') {
            this.currentMenuItem = 'Disengaged';
            this.activeDisengaged = true;
        }
        if (this.currentPageReference.attributes.name == 'Documents__c') {
            this.currentMenuItem = 'Documents';
            this.activeDocuments = true;
        }
        if (this.currentPageReference.attributes.name == 'Engaged_Contractors__c') {
            this.currentMenuItem = 'Engaged Contractors';
            this.activeEngaged = true;
        }
        if (this.currentPageReference.attributes.name == 'Onboarding_Tracker__c') {
            this.currentMenuItem = 'Onboarding Tracker';
            this.activeTracker = true;
        }

        if (this.activeDashboard || this.activeCompliance || this.activeDocuments) {
            setTimeout(() => {
                const subMenu = this.template.querySelector('.subMenuBar');

                if (subMenu) {
                    subMenu.style.padding = '10px 13.9rem'; // Add padding inline
                }

            }, 0.1);
        }
        if (this.activeEngaged || this.activeTracker || this.activeDisengaged) {
            setTimeout(() => {
                const subMenu = this.template.querySelector('.subMenuBar');

                if (subMenu) {
                    subMenu.style.padding = '10px 15.9rem'; // Add padding inline
                }

            }, 0.1);
        }


        document.addEventListener('click', this.handleOutsideClick.bind(this));

        let parentLabel = null;
        for (let item of this.menuSubMenuItems) {
            if (item.subMenu) {
                const foundItem = item.subMenu.find(subItem => subItem.label === this.currentMenuItem);
                if (foundItem) {
                    parentLabel = item.label;
                    this.parentMenuId = item.id;
                    this.subMenuId = foundItem.id;
                    item.selected = true;
                    this.subMenuList = item.subMenu;
                    this.subMenuAvaliable = true;
                    break;
                }
                else {
                    this.parentMenuId = null;
                    this.subMenuId = null;
                    item.selected = false;
                    this.subMenuList = [];
                    this.subMenuAvaliable = false;
                }
            }
        }

    }

    renderedCallback() {
        if (this.parentMenuId != null && this.subMenuId != null) {

            setTimeout(() => {
                const element = this.template.querySelector('[data-id="' + this.parentMenuId + '"]');

                if (element) {
                    element.classList.add('menuActive');
                } else {
                    console.log('Element not found');
                }

                const subelement = this.template.querySelector('[data-id="' + this.subMenuId + '"]');
                if (subelement) {
                    subelement.classList.add('hoverSubItems');
                    const iconImage = subelement.querySelector('.icon-image-smenu');
                    if (iconImage) {
                        iconImage.classList.add('whiteIcon'); // replace 'your-new-class' with the class you want to add
                    } else {
                        console.log('icon-image-smenu not found inside subelement');
                    }
                } else {
                    console.log('SubElement not found');
                }
            }, 10);

        }
        

        // if (this.globalStyleLoaded) return;
        //     this.globalStyleLoaded = true;

        //     loadStyle(this, `${globalStyle}/global.css`)
        //     .then(() => console.log('Global styles loaded successfully'))
        //     .catch(error => console.error('Error loading global styles:', error));
  

    }

    handleNavItemClick(event) {
        this.parentMenuId = null;
        this.subMenuId = null;
        let selectedNavId = event.currentTarget.dataset.id;
        const menuItems = this.template.querySelectorAll('.menuList');
        menuItems.forEach(item => item.classList.remove('menuActive'));
        event.currentTarget.classList.add('menuActive');
        this.currentEventMenu = event.currentTarget;
        this.menuSubMenuItems = this.menuSubMenuItems.map(item => ({
            ...item,
            selected: item.id === selectedNavId
        }));
        let selectedItem = this.menuSubMenuItems.find(item => item.id === selectedNavId);

        if (selectedItem && selectedItem.selected) {
            this.subMenuAvaliable = true;
            this.subMenuList = selectedItem.subMenu;
            if (selectedItem.subMenu && selectedItem.subMenu.length > 0) {
                if (selectedItem.label == 'Overview') {

                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: {
                            name: 'Home'
                        }
                    });

                }
                if (selectedItem.label == 'Contractors') {

                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: {
                            name: 'Engaged_Contractors__c'
                        }
                    });
                }
            }

            if (selectedItem.label == 'Finances') {


                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Finances__c'
                    }
                });
            }
            if (selectedItem.label == 'Marketplace') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Marketplace__c'
                    }
                });
            }
        } else {
            this.subMenuAvaliable = false;
            this.subMenuList = [];
        }


    }
   

    handleSubMenuClick(event) {

        let selectedTab = event.currentTarget.dataset.selectedmenu;

        if (selectedTab != this.currentMenuItem) {
            if (selectedTab === 'Dashboard') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Home'
                    }
                });
            } else if (selectedTab === 'Compliance') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Compliance__c'
                    }
                });
            } else if (selectedTab === 'Documents') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Documents__c'
                    }
                });
            } else if (selectedTab === 'Engaged Contractors') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Engaged_Contractors__c'
                    }
                });
            } else if (selectedTab === 'Onboarding Tracker') {

                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Onboarding_Tracker__c'
                    }
                });

            } else if (selectedTab === 'Disengaged') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'disengaged__c'
                    }
                });
            }
        }


    }

    deactivateAllTab() {
        this.activeDashboard = false;
        this.activeCompliance = false;
        this.activeDocuments = false;
        this.activeEngaged = false;
        this.activeTracker = false;
        this.activeDisengaged = false;
    }

    handleProfileClick(event) {
        event.stopPropagation();
        this.visibleProfileDropdown = !this.visibleProfileDropdown;

        if (this.visibleSettingDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleSettingDropdown = false;
        }
    }

    handleSettingIconClick(event) {
        event.stopPropagation();
        this.visibleSettingDropdown = !this.visibleSettingDropdown;

        if (this.visibleProfileDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleProfileDropdown = false;
        }
    }

    // Global Search Handling ---------------------------------------------------------------------------------------------
   

    onSearchTermChange(event) {
        this.globalSearchValue = event.target.value;
    }

    

    // New Contractor --------------------------------------------------------------------------------------------------------
    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }

    closeModal() {
        this.visibleNewContractorModal = false;
    }


    handleOutsideClick(event) {
        if (this.visibleProfileDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleProfileDropdown = false;
        }

        if (this.visibleSettingDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleSettingDropdown = false;
        }

        const searchListElement = this.template.querySelector('.search_list');
        const searchInputElement = this.template.querySelector('lightning-input'); 

        if (searchListElement && !searchListElement.contains(event.target) && (!searchInputElement || !searchInputElement.contains(event.target))) {
            
            this.accounts = [];
            this.noResultsFound = false;
            this.searchValue = '';
        }
    }

    handleLogout(event) {
        event.preventDefault();
				let redirectURL =  this.ORG_URL + "/secur/logout.jsp";
				window.location.href = redirectURL;
    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }


    // ------------------------------------------------ Search Feature start ------------------------------------------------ 


    handleSearchTermChange(event) {
        this.searchValue = event.target.value.trim();

        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }

        this.searchTimeout = setTimeout(() => {
            this.searchAccounts();
        }, 300);
    }

    searchAccounts() { 
        console.log('this.searchValue: ', this.searchValue);
        console.log('this.currentAccountId: ', this.currentAccountId);
        
        if (this.searchValue) {
            searchAccounts({ searchTerm: this.searchValue, recordId: this.currentAccountId })
                .then((result) => {
                    console.log(
                        'searchAccounts: ',
                        JSON.parse(JSON.stringify(result)));
                    
                    this.accounts = result;
                    this.searchError = undefined;
                })
                .catch((error) => {
                    this.searchError = error;
                    this.accounts = [];
                });
        } else {
            this.accounts = [];
        }
    }

    handleAccountClick(event) {

        const accountName = event.currentTarget.dataset.name;        
        const accountStatus = event.currentTarget.dataset.status;
        this.selectedAccountStatus = accountStatus;

        console.log('OUTPUTthisincludesStatus) : ',this.engagedContractorStatuses.includes(this.selectedAccountStatus));
        if (this.engagedContractorStatuses.includes(this.selectedAccountStatus)) {


            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Engaged_Contractors__c'
                },
                 // Global Search
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        } else if (this.disEngagedContractorStatuses.includes(this.selectedAccountStatus)) {

            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'disengaged__c'
                },
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        }
        else {

            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Onboarding_Tracker__c'
                },
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        }
    }

    get noResultsFound() {
        return this.searchValue && this.accounts.length === 0 && !this.error;
    }

    // ------------------------------------------------ Search Feature End ------------------------------------------------ 

}